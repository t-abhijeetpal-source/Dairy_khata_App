import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/navigation/app_page_routes.dart';
import '../../../core/state/selected_shift_notifier.dart';
import '../../../core/theme/theme.dart';
import '../../../widgets/dairy_app_bar.dart';
import '../../../core/utils/date_utils.dart' as app_date;
import '../../../data/models/milk_shift.dart';
import '../../../data/repository/dairy_repository.dart';
import '../../customers/screens/customer_delivery_calendar_screen.dart';
import '../widgets/customer_total_row.dart';

enum _SummaryView { byMonth, byDateRange }

class MonthSummaryScreen extends StatefulWidget {
  const MonthSummaryScreen({super.key});

  @override
  State<MonthSummaryScreen> createState() => _MonthSummaryScreenState();
}

class _MonthSummaryScreenState extends State<MonthSummaryScreen> {
  _SummaryView _view = _SummaryView.byMonth;
  late int _year;
  late int _month;
  late DateTime _rangeStart;
  late DateTime _rangeEnd;

  List<MonthTotalRow> _rows = [];
  bool _loading = true;
  SelectedShiftNotifier? _shiftNotifier;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
    _rangeStart = DateTime(now.year, now.month, 1);
    _rangeEnd = DateTime(now.year, now.month, now.day);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shiftNotifier = context.read<SelectedShiftNotifier>();
    if (_shiftNotifier != shiftNotifier) {
      _shiftNotifier?.removeListener(_onShiftChanged);
      _shiftNotifier = shiftNotifier;
      shiftNotifier.addListener(_onShiftChanged);
    }
  }

  void _onShiftChanged() {
    _load();
  }

  @override
  void dispose() {
    _shiftNotifier?.removeListener(_onShiftChanged);
    super.dispose();
  }

  void _normalizeRangeOrder() {
    final a = DateTime(_rangeStart.year, _rangeStart.month, _rangeStart.day);
    final b = DateTime(_rangeEnd.year, _rangeEnd.month, _rangeEnd.day);
    if (b.isBefore(a)) {
      _rangeStart = b;
      _rangeEnd = a;
    } else {
      _rangeStart = a;
      _rangeEnd = b;
    }
  }

  Future<void> _load() async {
    final repo = context.read<DairyRepository>();
    final shift = context.read<SelectedShiftNotifier>().shift;
    setState(() => _loading = true);
    List<MonthTotalRow> list;
    if (_view == _SummaryView.byMonth) {
      list = await repo.getMonthTotals(_year, _month, shift: shift);
    } else {
      _normalizeRangeOrder();
      final startStr = app_date.AppDateUtils.toStorageDate(_rangeStart);
      final endStr = app_date.AppDateUtils.toStorageDate(_rangeEnd);
      list = await repo.getTotalsForDateRange(startStr, endStr, shift: shift);
    }
    if (mounted) {
      setState(() {
        _rows = list;
        _loading = false;
      });
    }
  }

  void _onViewChanged(_SummaryView view) {
    if (_view == view) return;
    setState(() {
      _view = view;
      if (view == _SummaryView.byDateRange) {
        _rangeStart = DateTime(_year, _month, 1);
        final last = DateTime(_year, _month + 1, 0);
        final now = DateTime.now();
        if (now.year == _year && now.month == _month) {
          _rangeEnd = DateTime(_year, _month, now.day);
        } else {
          _rangeEnd = last;
        }
        _normalizeRangeOrder();
      } else {
        _year = _rangeEnd.year;
        _month = _rangeEnd.month;
      }
    });
    _load();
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
      });
      _load();
    }
  }

  Future<void> _pickRangeStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _rangeStart,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() {
        _rangeStart = picked;
        _normalizeRangeOrder();
      });
      _load();
    }
  }

  Future<void> _pickRangeEnd() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _rangeEnd,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() {
        _rangeEnd = picked;
        _normalizeRangeOrder();
      });
      _load();
    }
  }

  String get _rangeSummary =>
      '${app_date.AppDateUtils.toDisplayDate(_rangeStart)} → '
      '${app_date.AppDateUtils.toDisplayDate(_rangeEnd)}';

  Future<void> _openCustomerCalendar(MonthTotalRow row) async {
    final repo = context.read<DairyRepository>();
    final customer = await repo.getCustomerById(row.customerId);
    if (!mounted) return;
    if (customer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Customer not found.')),
      );
      return;
    }
    await Navigator.of(context).push<void>(
      AppPageRoutes.slideFade<void>(
        CustomerDeliveryCalendarScreen(customer: customer),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final shift = context.watch<SelectedShiftNotifier>().shift;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: DairyAppBar(
        title: _view == _SummaryView.byMonth
            ? 'Month summary'
            : 'Date range totals',
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: SegmentedButton<_SummaryView>(
              segments: const [
                ButtonSegment(
                  value: _SummaryView.byMonth,
                  label: Text('Month'),
                  icon: Icon(Icons.calendar_month_outlined),
                ),
                ButtonSegment(
                  value: _SummaryView.byDateRange,
                  label: Text('Date range'),
                  icon: Icon(Icons.date_range_outlined),
                ),
              ],
              selected: {_view},
              onSelectionChanged: (Set<_SummaryView> selected) {
                _onViewChanged(selected.first);
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              0,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: SegmentedButton<MilkShift>(
              segments: const [
                ButtonSegment(
                  value: MilkShift.morning,
                  label: Text('Morning'),
                  icon: Icon(Icons.wb_sunny_outlined),
                ),
                ButtonSegment(
                  value: MilkShift.evening,
                  label: Text('Evening'),
                  icon: Icon(Icons.nights_stay_outlined),
                ),
              ],
              selected: {shift},
              onSelectionChanged: (Set<MilkShift> selected) {
                context.read<SelectedShiftNotifier>().shift = selected.first;
              },
            ),
          ),
          if (_view == _SummaryView.byMonth)
            Material(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: InkWell(
                onTap: _pickMonth,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.calendar_month, color: scheme.primary),
                          const SizedBox(width: 12),
                          Text(
                            app_date.AppDateUtils.toDisplayMonth(_year, _month),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.arrow_drop_down),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${shift.displayLabel} route',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            Material(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                child: Column(
                  children: [
                    ListTile(
                      leading:
                          Icon(Icons.play_arrow_outlined, color: scheme.primary),
                      title: const Text('From'),
                      subtitle: Text(
                        app_date.AppDateUtils.toDisplayDate(_rangeStart),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _pickRangeStart,
                    ),
                    ListTile(
                      leading:
                          Icon(Icons.flag_outlined, color: scheme.primary),
                      title: const Text('To'),
                      subtitle: Text(
                        app_date.AppDateUtils.toDisplayDate(_rangeEnd),
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _pickRangeEnd,
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                      child: Text(
                        _rangeSummary,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    Text(
                      '${shift.displayLabel} route',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _rows.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.calendar_month_outlined,
                                size: 64,
                                color: Theme.of(context).colorScheme.outline,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _view == _SummaryView.byMonth
                                    ? 'No data for this month'
                                    : 'No data for this period',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _view == _SummaryView.byMonth
                                    ? 'Add customers and record daily deliveries to see totals here.'
                                    : 'Try a different date range or record deliveries for these days.',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _load,
                        child: ListView.builder(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.xs,
                            bottom: AppSpacing.lg,
                          ),
                          itemCount: _rows.length,
                          itemBuilder: (context, index) {
                            final row = _rows[index];
                            return CustomerTotalRow(
                              row: row,
                              onTap: () => _openCustomerCalendar(row),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
