import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/state/selected_shift_notifier.dart';
import '../../../core/theme/theme.dart';
import '../../../widgets/dairy_app_bar.dart';
import '../../../core/utils/date_utils.dart' as app_date;
import '../../../data/models/delivery.dart';
import '../../../data/models/milk_shift.dart';
import '../../../data/repository/dairy_repository.dart';
import '../widgets/day_delivery_list.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  DateTime _selectedDate = DateTime.now();
  List<DeliveryWithCustomer> _deliveries = [];
  bool _loading = true;
  SelectedShiftNotifier? _shiftNotifier;

  Future<void> _load() async {
    final repo = context.read<DairyRepository>();
    final shift = context.read<SelectedShiftNotifier>().shift;
    final dateStr = app_date.AppDateUtils.toStorageDate(_selectedDate);
    setState(() => _loading = true);
    final list = await repo.getDeliveriesForDate(dateStr, shift: shift);
    if (mounted) {
      setState(() {
        _deliveries = list;
        _loading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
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

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = picked;
      });
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final shift = context.watch<SelectedShiftNotifier>().shift;
    return Scaffold(
      appBar: const DairyAppBar(title: 'History'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.xs,
              AppSpacing.md,
              AppSpacing.xxs,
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
          Material(
            elevation: 1,
            shadowColor:
                Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
            color: Theme.of(context).colorScheme.primaryContainer,
            child: InkWell(
              onTap: _pickDate,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.md,
                  horizontal: AppSpacing.md,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.calendar_today),
                        const SizedBox(width: 12),
                        Text(
                          app_date.AppDateUtils.toDisplayDate(_selectedDate),
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.edit_calendar, size: 20),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${shift.displayLabel} route',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.onPrimaryContainer,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : DayDeliveryList(items: _deliveries),
          ),
        ],
      ),
    );
  }
}
