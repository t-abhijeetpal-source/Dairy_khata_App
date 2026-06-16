import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/sync/dairy_firestore_sync.dart';
import '../../../core/services/bill_pdf_labels.dart';
import '../../../core/services/bill_pdf_service.dart';
import '../../../core/utils/bill_pdf_day_rows.dart';
import '../../../core/utils/date_utils.dart' as app_date;
import '../../../core/utils/ledger_money.dart';
import '../../../core/utils/profile_prefs.dart';
import '../../../core/utils/upi_static_uri.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/dairy_app_bar.dart';
import '../../../data/models/bill_settlement.dart';
import '../../../data/models/customer.dart';
import '../../../data/models/delivery.dart';
import '../../../data/models/ledger_entry.dart';
import '../../../data/repository/dairy_repository.dart';

enum _BillPeriodKind { byMonth, customRange }

const _kPrefsBillRatePrefix = 'bill_rate_per_litre_';

String _ratePrefsKey(Customer c) {
  if (c.id.isNotEmpty) return '$_kPrefsBillRatePrefix${c.id}';
  return '$_kPrefsBillRatePrefix'
      'pending_${Object.hash(c.name, c.createdAt, c.phone)}';
}

class CustomerBillScreen extends StatefulWidget {
  const CustomerBillScreen({super.key, required this.customer});

  final Customer customer;

  @override
  State<CustomerBillScreen> createState() => _CustomerBillScreenState();
}

class _CustomerBillScreenState extends State<CustomerBillScreen> {
  _BillPeriodKind _periodKind = _BillPeriodKind.byMonth;

  late int _year;
  late int _month;
  late DateTime _billThrough;

  late DateTime _customStart;
  late DateTime _customEnd;

  late Customer _customer;

  final TextEditingController _rateController = TextEditingController(text: '0');
  final TextEditingController _paidController = TextEditingController();
  Timer? _rateSaveDebounce;

  double _totalLiters = 0;
  bool _loading = true;
  String? _loadError;
  bool _sharing = false;
  bool _recording = false;
  LedgerEntry? _settlementForPeriod;

  DateTime get _monthStart => DateTime(_year, _month, 1);
  DateTime get _monthEnd => DateTime(_year, _month + 1, 0);

  String get _monthRangeStartStr =>
      app_date.AppDateUtils.firstDayOfMonthStr(_year, _month);
  String get _monthRangeEndStr =>
      app_date.AppDateUtils.toStorageDate(_billThrough);

  String get _customRangeStartStr =>
      app_date.AppDateUtils.toStorageDate(_customStart);
  String get _customRangeEndStr =>
      app_date.AppDateUtils.toStorageDate(_customEnd);

  String get _activeStartStr => _periodKind == _BillPeriodKind.byMonth
      ? _monthRangeStartStr
      : _customRangeStartStr;
  String get _activeEndStr => _periodKind == _BillPeriodKind.byMonth
      ? _monthRangeEndStr
      : _customRangeEndStr;

  void _clampBillThroughToMonth() {
    final first = _monthStart;
    final last = _monthEnd;
    final now = DateTime.now();
    if (_billThrough.isBefore(first) || _billThrough.isAfter(last)) {
      final isCurrentMonth = now.year == _year && now.month == _month;
      _billThrough = isCurrentMonth
          ? DateTime(
              _year,
              _month,
              now.day.clamp(1, last.day),
            )
          : last;
    }
  }

  void _normalizeCustomRange() {
    final a = DateTime(_customStart.year, _customStart.month, _customStart.day);
    final b = DateTime(_customEnd.year, _customEnd.month, _customEnd.day);
    if (b.isBefore(a)) {
      _customStart = b;
      _customEnd = a;
    } else {
      _customStart = a;
      _customEnd = b;
    }
  }

  @override
  void initState() {
    super.initState();
    _customer = widget.customer;
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
    _billThrough = DateTime(now.year, now.month, now.day);
    _clampBillThroughToMonth();
    _customStart = DateTime(now.year, now.month, 1);
    _customEnd = DateTime(now.year, now.month, now.day);
    _normalizeCustomRange();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadSavedRate();
      _prefetchDeliveriesForBillCache();
      _loadTotals();
    });
    _rateController.addListener(_onRateTextChanged);
  }

  Future<void> _loadSavedRate() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_ratePrefsKey(_customer));
    if (!mounted) return;
    final text = (saved == null || saved.isEmpty) ? '0' : saved;
    setState(() => _rateController.text = text);
  }

  void _onRateTextChanged() {
    setState(() {});
    _rateSaveDebounce?.cancel();
    _rateSaveDebounce = Timer(const Duration(milliseconds: 600), () async {
      final prefs = await SharedPreferences.getInstance();
      final key = _ratePrefsKey(_customer);
      var value = _rateController.text.trim();
      if (value.isEmpty) value = '0';
      await prefs.setString(key, value);
      final customerId = _customer.id;
      if (customerId.isNotEmpty) {
        final rate = double.tryParse(value) ?? 0;
        if (rate > 0) {
          try {
            await context.read<DairyRepository>().upsertCustomerRate(
                  customerId,
                  rate,
                );
          } on Object {
            // Offline or transient — SharedPreferences remains source for UI.
          }
        }
      }
    });
  }

  @override
  void dispose() {
    _rateSaveDebounce?.cancel();
    _rateController.removeListener(_onRateTextChanged);
    _rateController.dispose();
    _paidController.dispose();
    super.dispose();
  }

  /// Warms Firestore local cache for this customer's deliveries (helps bill/PDF offline).
  void _prefetchDeliveriesForBillCache() {
    final repo = context.read<DairyRepository>();
    final id = widget.customer.id;
    final end = app_date.AppDateUtils.toStorageDate(DateTime.now());
    unawaited(
      repo
          .getDeliveriesForCustomerInRange(id, '2020-01-01', end)
          .onError((Object? e, StackTrace st) => <Delivery>[]),
    );
  }

  Customer _resolveCustomerSnapshot(Customer? fresh, DairyFirestoreSync sync) {
    if (fresh != null) return fresh;
    if (!sync.isDisabled) {
      for (final c in sync.allCustomers) {
        if (c.id == widget.customer.id) return c;
      }
    }
    return widget.customer;
  }

  Future<void> _loadTotals() async {
    final repo = context.read<DairyRepository>();
    final sync = context.read<DairyFirestoreSync>();
    setState(() {
      _loading = true;
      _loadError = null;
    });
    if (_periodKind == _BillPeriodKind.customRange) {
      _normalizeCustomRange();
    }
    final cid = widget.customer.id;
    try {
      final liters = await repo.getTotalLitersForCustomerInRange(
        cid,
        _activeStartStr,
        _activeEndStr,
      );
      final fresh = await repo.getCustomerById(cid);
      final settlement = await repo.getLedgerSettlementForPeriod(
        cid,
        _activeStartStr,
        _activeEndStr,
      );
      if (!mounted) return;
      setState(() {
        _totalLiters = liters;
        _customer = _resolveCustomerSnapshot(fresh, sync);
        _settlementForPeriod = settlement;
        _loading = false;
      });
      if (!mounted) return;
      if (settlement != null) {
        _paidController.text = settlement.amountPaidRupees.toStringAsFixed(2);
      } else {
        _paidController.clear();
      }
    } on Object catch (e) {
      if (!mounted) return;
      setState(() {
        _loadError = e.toString();
        _customer = _resolveCustomerSnapshot(null, sync);
        _loading = false;
      });
    }
  }

  void _onPeriodKindChanged(_BillPeriodKind kind) {
    if (_periodKind == kind) return;
    setState(() {
      if (kind == _BillPeriodKind.customRange) {
        _customStart = _monthStart;
        _customEnd = _billThrough;
        _normalizeCustomRange();
      } else {
        _year = _customEnd.year;
        _month = _customEnd.month;
        _billThrough = _customEnd;
        _clampBillThroughToMonth();
      }
      _periodKind = kind;
    });
    _loadTotals();
  }

  Future<void> _pickMonth() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(_year, _month, 1),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() {
        _year = picked.year;
        _month = picked.month;
        _clampBillThroughToMonth();
      });
      _loadTotals();
    }
  }

  Future<void> _pickBillThrough() async {
    final first = _monthStart;
    final last = _monthEnd;
    final picked = await showDatePicker(
      context: context,
      initialDate: _billThrough,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null && mounted) {
      setState(() => _billThrough = picked);
      _loadTotals();
    }
  }

  Future<void> _pickCustomStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _customStart,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() {
        _customStart = picked;
        _normalizeCustomRange();
      });
      _loadTotals();
    }
  }

  Future<void> _pickCustomEnd() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _customEnd,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() {
        _customEnd = picked;
        _normalizeCustomRange();
      });
      _loadTotals();
    }
  }

  double? _parseRate() {
    final t = _rateController.text.trim();
    if (t.isEmpty) return null;
    return double.tryParse(t.replaceAll(',', '.'));
  }

  /// Milk only (liters × rate).
  double? get _milkSubtotalRupees {
    final rate = _parseRate();
    if (rate == null || rate < 0) return null;
    return LedgerMoney.milkSubtotal(_totalLiters, rate);
  }

  /// Live preview for a period not yet settled (uses current customer ledger).
  double get _liveAmountDueRupees {
    final milk = _milkSubtotalRupees;
    if (milk != null) {
      return LedgerMoney.amountDue(milk, _customer.ledgerBalanceRupees);
    }
    return LedgerMoney.amountDue(0, _customer.ledgerBalanceRupees);
  }

  /// Opening balance **for this bill period**: snapshot when settled, else running ledger.
  double get _billOpeningBalanceRupees {
    final s = _settlementForPeriod;
    if (s != null) return s.ledgerBeforeRupees;
    return _customer.ledgerBalanceRupees;
  }

  /// Milk subtotal for this bill: snapshot when settled so prior-month edits do not skew UI.
  double? get _billMilkSubtotalRupees {
    final s = _settlementForPeriod;
    if (s != null) return s.milkSubtotalRupees;
    return _milkSubtotalRupees;
  }

  double get _billAmountDueRupees {
    final s = _settlementForPeriod;
    if (s != null) return s.amountDueRupees;
    return _liveAmountDueRupees;
  }

  String _openingBalanceUiLine(AppLocalizations l) {
    final b = _billOpeningBalanceRupees;
    if (b == 0) {
      return l.pdfBalanceLineNeutral;
    }
    if (b > 0) {
      return '${l.billOpeningBalance} (${l.billOpeningCreditDetail}): '
          '₹${b.toStringAsFixed(2)}';
    }
    return '${l.billOpeningBalance} (${l.billOpeningDebtDetail}): '
        '₹${(-b).toStringAsFixed(2)}';
  }

  Future<void> _submitSettlement() async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final rate = _parseRate();
    if (rate == null || rate < 0) return;
    final paid = double.tryParse(_paidController.text.replaceAll(',', '.'));
    if (paid == null || paid < 0) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.billPaidInvalid)));
      return;
    }
    final existing = _settlementForPeriod;
    if (existing == null) {
      setState(() => _recording = true);
      try {
        final repo = context.read<DairyRepository>();
        await repo.recordBillSettlement(
          BillSettlementInput(
            customerId: _customer.id,
            periodStart: _activeStartStr,
            periodEnd: _activeEndStr,
            periodKind:
                _periodKind == _BillPeriodKind.byMonth ? 'month' : 'custom',
            totalLiters: _totalLiters,
            ratePerLitre: rate,
            amountPaidRupees: paid,
          ),
        );
        if (mounted) {
          _paidController.text = paid.toStringAsFixed(2);
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.billSettlementSaved)),
          );
        }
        await _loadTotals();
      } on DuplicateBillSettlementException catch (_) {
        if (mounted) {
          messenger.showSnackBar(
            SnackBar(content: Text(l10n.billSettlementDuplicate)),
          );
          await _loadTotals();
        }
      } catch (e) {
        if (mounted) {
          messenger.showSnackBar(SnackBar(content: Text('$e')));
        }
      } finally {
        if (mounted) setState(() => _recording = false);
      }
      return;
    }

    setState(() => _recording = true);
    try {
      final repo = context.read<DairyRepository>();
      await repo.updateBillSettlementPaid(
        BillSettlementPaidUpdateInput(
          customerId: _customer.id,
          periodStart: _activeStartStr,
          periodEnd: _activeEndStr,
          amountPaidRupees: paid,
        ),
      );
      if (mounted) {
        _paidController.text = paid.toStringAsFixed(2);
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.billSettlementUpdated)),
        );
      }
      await _loadTotals();
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _recording = false);
    }
  }

  String _periodExplanationText(AppLocalizations l) {
    if (_periodKind == _BillPeriodKind.byMonth) {
      return l.billPeriodExplanation(
        app_date.AppDateUtils.toDisplayDate(_monthStart),
        app_date.AppDateUtils.toDisplayDate(_billThrough),
      );
    }
    return l.billPeriodExplanation(
      app_date.AppDateUtils.toDisplayDate(_customStart),
      app_date.AppDateUtils.toDisplayDate(_customEnd),
    );
  }

  String get _periodRangeText {
    if (_periodKind == _BillPeriodKind.byMonth) {
      return '${app_date.AppDateUtils.toDisplayDate(_monthStart)} – '
          '${app_date.AppDateUtils.toDisplayDate(_billThrough)}';
    }
    return '${app_date.AppDateUtils.toDisplayDate(_customStart)} – '
        '${app_date.AppDateUtils.toDisplayDate(_customEnd)}';
  }

  Future<void> _shareBillPdf() async {
    if (_sharing || _loading || !mounted) return;
    setState(() => _sharing = true);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      final repo = context.read<DairyRepository>();
      final deliveries = await repo.getDeliveriesForCustomerInRange(
        _customer.id,
        _activeStartStr,
        _activeEndStr,
      );
      final daily = buildBillPdfDayRows(
        startDateStr: _activeStartStr,
        endDateStr: _activeEndStr,
        deliveries: deliveries,
        textAbsent: l10n.pdfDayAbsent,
        textNoEntry: l10n.pdfDayNoEntry,
      );

      final prefs = await SharedPreferences.getInstance();
      final vpaRaw = prefs.getString(kBillUpiVpaKey) ?? '';
      final payeeRaw = prefs.getString(kBillUpiPayeeNameKey) ?? '';
      final vpa = vpaRaw.trim();
      final payeeName = payeeRaw.trim();
      final upiUri = buildStaticUpiPayUri(
        vpa: vpa,
        payeeName: payeeName.isEmpty ? 'Payee' : payeeName,
      );
      final dairyName = (prefs.getString(kProfileDairyNameKey) ?? '').trim();
      final ownerName = (prefs.getString(kProfileOwnerNameKey) ?? '').trim();
      final qrPath = prefs.getString(kProfileUpiQrImagePathKey);

      final settlement = _settlementForPeriod;
      final rateTextRaw = _rateController.text.trim();
      final rate = _parseRate();
      LedgerPdfParams? ledgerPdf;
      String? payableText;
      if (settlement != null) {
        payableText = 'Rs. ${settlement.amountDueRupees.toStringAsFixed(2)}';
        ledgerPdf = LedgerPdfParams(
          openingBalanceRupees: settlement.ledgerBeforeRupees,
          milkSubtotalRupees: settlement.milkSubtotalRupees,
          amountDueRupees: settlement.amountDueRupees,
          recordedPaidRupees: settlement.amountPaidRupees,
          recordedClosingRupees: settlement.ledgerAfterRupees,
        );
      } else if (rate != null && rate >= 0) {
        final milk = LedgerMoney.milkSubtotal(_totalLiters, rate);
        final due = LedgerMoney.amountDue(milk, _customer.ledgerBalanceRupees);
        payableText = 'Rs. ${due.toStringAsFixed(2)}';
        ledgerPdf = LedgerPdfParams(
          openingBalanceRupees: _customer.ledgerBalanceRupees,
          milkSubtotalRupees: milk,
          amountDueRupees: due,
          recordedPaidRupees: null,
          recordedClosingRupees: null,
        );
      }

      final rateTextForPdf = settlement != null
          ? settlement.ratePerLitre.toStringAsFixed(2)
          : rateTextRaw;
      final litersForPdf =
          settlement != null ? settlement.totalLiters : _totalLiters;

      final generatedAt = DateTime.now();
      final labels = BillPdfLabels.fromL10n(
        l10n,
        dairyNameTrimmed: dairyName,
        ownerNameTrimmed: ownerName,
        generatedAt: generatedAt,
        presentDays: daily.presentDays,
        absentDays: daily.absentDays,
        noEntryDays: daily.noEntryDays,
        upiIdTrimmed: vpa,
        customerPhoneTrimmed: _customer.phone,
        ledgerPdf: ledgerPdf,
      );
      final input = BillPdfInput(
        customerId: _customer.id,
        customerName: _customer.name,
        customerPhone: _customer.phone,
        periodRangeText: _periodRangeText,
        periodExplanation: _periodExplanationText(l10n),
        totalLiters: litersForPdf,
        rateFieldText: rateTextForPdf.isEmpty ? '-' : rateTextForPdf,
        totalPayableText: payableText,
        upiVpa: vpa.isEmpty ? null : vpa,
        upiQrUri: upiUri,
        generatedAt: generatedAt,
        dayRows: daily.rows,
        dailyPresentDays: daily.presentDays,
        dailyAbsentDays: daily.absentDays,
        dailyNoEntryDays: daily.noEntryDays,
        labels: labels,
        upiQrImagePath: qrPath,
      );

      final file = await BillPdfService.buildPdfFile(input);
      final name = p.basename(file.path);
      await Share.shareXFiles(
        [
          XFile(
            file.path,
            mimeType: 'application/pdf',
            name: name,
          ),
        ],
        subject: l10n.shareBillSubject(_customer.name),
        text: l10n.shareBillText,
      );
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.shareBillError(e.toString()))),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _sharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final milk = _billMilkSubtotalRupees;
    final due = _billAmountDueRupees;
    final rateOk = _settlementForPeriod != null ||
        (_parseRate() != null && _parseRate()! >= 0);

    return Scaffold(
      appBar: DairyAppBar(
        centerTitle: false,
        title: l10n.billTitle(_customer.name),
        actions: [
          if (_sharing)
            const Padding(
              padding: EdgeInsets.only(right: 20, top: 12, bottom: 12),
              child: AspectRatio(
                aspectRatio: 1,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.share_rounded),
              tooltip: l10n.shareBillPdfTooltip,
              onPressed: _loading ? null : _shareBillPdf,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SegmentedButton<_BillPeriodKind>(
              segments: const [
                ButtonSegment(
                  value: _BillPeriodKind.byMonth,
                  label: Text('By month'),
                  icon: Icon(Icons.calendar_month_outlined),
                ),
                ButtonSegment(
                  value: _BillPeriodKind.customRange,
                  label: Text('Date range'),
                  icon: Icon(Icons.date_range_outlined),
                ),
              ],
              selected: {_periodKind},
              onSelectionChanged: (Set<_BillPeriodKind> selected) {
                _onPeriodKindChanged(selected.first);
              },
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Period',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  if (_periodKind == _BillPeriodKind.byMonth) ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading:
                          Icon(Icons.calendar_month, color: scheme.primary),
                      title: const Text('Month'),
                      subtitle: Text(
                        app_date.AppDateUtils.toDisplayMonth(_year, _month),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _pickMonth,
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.event, color: scheme.primary),
                      title: const Text('Bill through'),
                      subtitle: Text(
                        app_date.AppDateUtils.toDisplayDate(_billThrough),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _pickBillThrough,
                    ),
                  ] else ...[
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.play_arrow_outlined,
                        color: scheme.primary,
                      ),
                      title: const Text('From'),
                      subtitle: Text(
                        app_date.AppDateUtils.toDisplayDate(_customStart),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _pickCustomStart,
                    ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(Icons.flag_outlined, color: scheme.primary),
                      title: const Text('To'),
                      subtitle: Text(
                        app_date.AppDateUtils.toDisplayDate(_customEnd),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _pickCustomEnd,
                    ),
                  ],
                  const SizedBox(height: 8),
                  Text(
                    _periodExplanationText(l10n),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Totals',
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 12),
                  if (_loadError != null && !_loading) ...[
                    Material(
                      color: scheme.errorContainer.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Could not load bill data. You can retry, or use cached totals if you were online before.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onErrorContainer,
                              ),
                            ),
                            TextButton(
                              onPressed: _loadTotals,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (_loading)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total milk',
                          style: theme.textTheme.bodyLarge,
                        ),
                        Text(
                          '${_totalLiters.toStringAsFixed(2)} L',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _openingBalanceUiLine(l10n),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    if (_settlementForPeriod != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        l10n.billPeriodAlreadySettled,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: scheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    TextField(
                      controller: _rateController,
                      decoration: const InputDecoration(
                        labelText: 'Rate per litre',
                        hintText: 'e.g. 52',
                        prefixIcon: Icon(Icons.currency_rupee),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[\d.,]'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.billMilkSubtotal,
                          style: theme.textTheme.titleSmall,
                        ),
                        Text(
                          milk != null
                              ? '₹${milk.toStringAsFixed(2)}'
                              : '—',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.billAmountDue,
                          style: theme.textTheme.titleMedium,
                        ),
                        Text(
                          rateOk
                              ? '₹${due.toStringAsFixed(2)}'
                              : '—',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: scheme.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _paidController,
                      decoration: InputDecoration(
                        labelText: l10n.billAmountPaid,
                        prefixIcon: const Icon(Icons.payments_outlined),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(
                          RegExp(r'[\d.,]'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: _recording || !rateOk ? null : _submitSettlement,
                      icon: _recording
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(
                              _settlementForPeriod == null
                                  ? Icons.save_outlined
                                  : Icons.edit_outlined,
                            ),
                      label: Text(
                        _settlementForPeriod == null
                            ? l10n.billRecordPayment
                            : l10n.billUpdatePayment,
                      ),
                    ),
                    if (_parseRate() != null && _parseRate()! < 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'Rate cannot be negative.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.error,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
