import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../core/state/app_shell_controller.dart';
import '../../../core/state/selected_date_notifier.dart';
import '../../../core/utils/date_utils.dart' as app_date;
import '../../../core/utils/liters_display.dart';
import '../../../data/models/customer.dart';
import '../../../data/models/delivery.dart';
import '../../../data/repository/dairy_repository.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widgets/dairy_app_bar.dart';

/// Month view of one customer’s delivery records: green = delivered, red = absent.
class CustomerDeliveryCalendarScreen extends StatefulWidget {
  const CustomerDeliveryCalendarScreen({
    super.key,
    required this.customer,
  });

  final Customer customer;

  @override
  State<CustomerDeliveryCalendarScreen> createState() =>
      _CustomerDeliveryCalendarScreenState();
}

class _CustomerDeliveryCalendarScreenState
    extends State<CustomerDeliveryCalendarScreen> {
  late int _year;
  late int _month;
  List<Delivery> _deliveries = [];
  bool _loading = true;

  static const _presentFill = Color(0xFF2E7D32);
  static const _absentFill = Color(0xFFC62828);

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final repo = context.read<DairyRepository>();
    setState(() => _loading = true);
    final list = await repo.getForCustomerAndMonth(
      widget.customer.id,
      _year,
      _month,
    );
    if (!mounted) return;
    setState(() {
      _deliveries = list;
      _loading = false;
    });
  }

  void _prevMonth() {
    setState(() {
      if (_month == 1) {
        _month = 12;
        _year--;
      } else {
        _month--;
      }
    });
    _load();
  }

  void _nextMonth() {
    setState(() {
      if (_month == 12) {
        _month = 1;
        _year++;
      } else {
        _month++;
      }
    });
    _load();
  }

  Map<String, Delivery> get _byDate {
    return {for (final d in _deliveries) d.date: d};
  }

  void _showDayDetailSheet(DateTime date, Delivery? delivery) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context)!;
    final dateLabel = app_date.AppDateUtils.toDisplayDate(date);

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  dateLabel,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.customer.name,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 16),
                if (delivery == null)
                  Text(
                    l10n.calendarNoDeliveryYet,
                    style: theme.textTheme.bodyLarge,
                  )
                else if (delivery.isPresent)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        l10n.calendarMilkDelivered,
                        style: theme.textTheme.bodyLarge,
                      ),
                      const Spacer(),
                      Text(
                        '${formatLitersDisplay(delivery.liters)} L',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: _presentFill,
                        ),
                      ),
                    ],
                  )
                else
                  Row(
                    children: [
                      Icon(Icons.cancel_outlined, color: _absentFill, size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          l10n.calendarAbsentLong,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: _absentFill,
                          ),
                        ),
                      ),
                    ],
                  ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    if (!context.mounted) return;
                    context.read<SelectedDateNotifier>().selectedDate = date;
                    context.read<AppShellController>().requestTab(0);
                    Navigator.of(context).pop();
                  },
                  icon: const Icon(Icons.edit_calendar_outlined),
                  label: Text(l10n.calendarRecordOnToday),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.calendarOpensTodayHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Text(l10n.close),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final byDate = _byDate;
    final first = DateTime(_year, _month, 1);
    final int daysInMonth = DateTime(_year, _month + 1, 0).day;
    // Monday-first grid (consistent with ISO weekday).
    final int leading =
        (first.weekday - DateTime.monday + 7) % 7;
    final today = DateTime.now();
    final isThisMonth =
        today.year == _year && today.month == _month;

    return Scaffold(
      appBar: DairyAppBar(
        centerTitle: false,
        titleWidget: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.customer.name,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
            Text(
              widget.customer.shift.displayLabel,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: _prevMonth,
                        icon: const Icon(Icons.chevron_left),
                        tooltip: 'Previous month',
                      ),
                      Expanded(
                        child: Text(
                          app_date.AppDateUtils.toDisplayMonth(_year, _month),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: _nextMonth,
                        icon: const Icon(Icons.chevron_right),
                        tooltip: 'Next month',
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(7, (i) {
                      // Jan 2, 2023 is Monday — labels follow device locale.
                      final d = DateTime(2023, 1, 2 + i);
                      final label = DateFormat.E().format(d);
                      return Expanded(
                        child: Center(
                          child: Text(
                            label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 4),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                      childAspectRatio: 1,
                    ),
                    itemCount: leading + daysInMonth,
                    itemBuilder: (context, index) {
                      if (index < leading) {
                        return const SizedBox.shrink();
                      }
                      final day = index - leading + 1;
                      final date = DateTime(_year, _month, day);
                      final key = app_date.AppDateUtils.toStorageDate(date);
                      final delivery = byDate[key];
                      final isToday = isThisMonth &&
                          day == today.day;

                      Color? fill;
                      if (delivery != null) {
                        fill =
                            delivery.isPresent ? _presentFill : _absentFill;
                      }

                      final dayCell = Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: fill?.withValues(alpha: 0.2),
                          border: Border.all(
                            color: isToday
                                ? theme.colorScheme.primary
                                : (fill ??
                                    theme.colorScheme.outlineVariant),
                            width: isToday ? 2 : 1,
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$day',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: fill ?? theme.colorScheme.onSurface,
                              ),
                            ),
                            if (delivery != null)
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.only(top: 2),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: fill,
                                ),
                              ),
                          ],
                        ),
                      );
                      final detailLabel = delivery == null
                          ? l10n.calendarNoRecordDay
                          : delivery.isPresent
                              ? l10n.calendarLitresSuffix(
                                  formatLitersDisplay(delivery.liters),
                                )
                              : l10n.pdfDayAbsent;
                      return Semantics(
                        label: l10n.calendarDaySemantics(day, detailLabel),
                        button: true,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => _showDayDetailSheet(date, delivery),
                            customBorder: const CircleBorder(),
                            child: dayCell,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.calendarLegend,
                    style: theme.textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  _LegendRow(
                    color: _presentFill,
                    label: l10n.calendarLegendPresent,
                  ),
                  const SizedBox(height: 6),
                  _LegendRow(
                    color: _absentFill,
                    label: l10n.calendarLegendAbsent,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l10n.calendarFooterHint,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
