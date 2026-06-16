import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../core/database/tables.dart';
import '../../../core/theme/theme.dart';
import '../../../data/models/customer.dart';
import '../../../data/models/milk_type.dart';
import '../../../data/models/delivery.dart';
import '../../../data/repository/dairy_repository.dart';
import '../../../l10n/app_localizations.dart';

/// Preset amounts shown in the dropdown (litres).
const List<double> _kPresetLiters = [
  0.5,
  1,
  1.25,
  1.5,
  2,
  2.25,
  2.5,
  3,
  3.5,
  4,
  4.5,
  5,
];

/// Menu index for “type your own amount”.
const int _kOtherSlot = -1;

class CustomerRow extends StatefulWidget {
  const CustomerRow({
    super.key,
    required this.customer,
    required this.date,
    this.existingDelivery,
    required this.onSaved,
  });

  final Customer customer;
  final String date;
  final Delivery? existingDelivery;
  final VoidCallback onSaved;

  @override
  State<CustomerRow> createState() => _CustomerRowState();
}

class _CustomerRowState extends State<CustomerRow> {
  late bool isPresent;
  late TextEditingController _controller;
  late int _amountSlot;

  static const double _eps = 1e-6;

  static String _formatPresetForField(double p) {
    final r = p.roundToDouble();
    if ((p - r).abs() < _eps) return r.toInt().toString();
    var s = p.toString();
    if (s.contains('.')) {
      s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
    }
    return s;
  }

  static String _dropdownLabel(double p) {
    final r = p.roundToDouble();
    if ((p - r).abs() < _eps) {
      return '${r.toInt()} L';
    }
    return '$p L';
  }

  /// Index in [_kPresetLiters] if [v] matches a preset, else [_kOtherSlot].
  static int _slotForLiters(double? v) {
    if (v == null || v <= 0) return 0;
    for (var i = 0; i < _kPresetLiters.length; i++) {
      if ((v - _kPresetLiters[i]).abs() < _eps) return i;
    }
    return _kOtherSlot;
  }

  void _applyLitersToState(double? liters) {
    final slot = _slotForLiters(liters);
    _amountSlot = slot;
    if (slot == _kOtherSlot) {
      _controller.text = liters != null && liters > 0
          ? _formatPresetForField(liters)
          : '';
    } else {
      _controller.text = _formatPresetForField(_kPresetLiters[slot]);
    }
  }

  @override
  void initState() {
    super.initState();
    isPresent = widget.existingDelivery?.isPresent ?? true;
    _controller = TextEditingController();
    _applyLitersToState(widget.existingDelivery?.liters);
  }

  @override
  void didUpdateWidget(CustomerRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.existingDelivery != widget.existingDelivery ||
        oldWidget.date != widget.date) {
      isPresent = widget.existingDelivery?.isPresent ?? true;
      _applyLitersToState(widget.existingDelivery?.liters);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _persistDelivery() async {
    final repo = context.read<DairyRepository>();
    final raw = double.tryParse(_controller.text.trim());
    final lit = isPresent ? ((raw != null && raw >= 0) ? raw : 0.0) : 0.0;
    final delivery = Delivery(
      id: widget.existingDelivery?.id ?? '',
      customerId: widget.customer.id,
      date: widget.date,
      liters: isPresent ? lit : null,
      status: isPresent ? Tables.statusPresent : Tables.statusAbsent,
      notes: null,
    );
    try {
      await repo.upsertDelivery(delivery);
      if (mounted) widget.onSaved();
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.couldNotSave(e.toString()))),
        );
      }
    }
  }

  Future<void> _onPresentAbsentChanged(Set<bool> selected) async {
    setState(() {
      isPresent = selected.first;
      if (!isPresent) {
        _controller.clear();
        _amountSlot = 0;
      } else {
        _applyLitersToState(widget.existingDelivery?.liters);
      }
    });
    await _persistDelivery();
  }

  void _onDropdownChanged(int? slot) {
    if (slot == null || !isPresent) return;
    setState(() {
      _amountSlot = slot;
      if (slot == _kOtherSlot) {
        if (_controller.text.trim().isEmpty) {
          _controller.clear();
        }
      } else {
        _controller.text = _formatPresetForField(_kPresetLiters[slot]);
      }
    });
  }

  Widget _saveButton(AppLocalizations l10n) {
    return FilledButton.icon(
      onPressed: isPresent ? _persistDelivery : null,
      icon: const Icon(Icons.save, size: 24),
      label: Text(l10n.customerSave),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.md),
        side: BorderSide(
          color: scheme.outline.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.sm - 2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    widget.customer.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: _MilkTypeBadge(type: widget.customer.milkType),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(l10n.customerPresent),
                  icon: const Icon(Icons.check_circle_outline),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(l10n.customerAbsent),
                  icon: const Icon(Icons.cancel_outlined),
                ),
              ],
              selected: {isPresent},
              onSelectionChanged: _onPresentAbsentChanged,
            ),
            if (isPresent) ...[
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SizedBox(
                    width: 156,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.milkAmount,
                        border: const OutlineInputBorder(),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 12,
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _amountSlot,
                          isExpanded: true,
                          isDense: true,
                          menuMaxHeight: 280,
                          items: [
                            for (var i = 0; i < _kPresetLiters.length; i++)
                              DropdownMenuItem<int>(
                                value: i,
                                child: Text(_dropdownLabel(_kPresetLiters[i])),
                              ),
                            DropdownMenuItem<int>(
                              value: _kOtherSlot,
                              child: Text(l10n.otherAmount),
                            ),
                          ],
                          onChanged: isPresent ? _onDropdownChanged : null,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  _saveButton(l10n),
                ],
              ),
              if (_amountSlot == _kOtherSlot) ...[
                const SizedBox(height: 10),
                TextField(
                  controller: _controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
                  ],
                  decoration: InputDecoration(
                    labelText: l10n.typeAmount,
                    hintText: l10n.amountHint,
                    suffixText: 'L',
                    border: const OutlineInputBorder(),
                    isDense: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
              ],
            ],
            if (!isPresent) ...[
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: _saveButton(l10n),
              ),
            ],
            SizedBox(height: isPresent ? 8 : 4),
            Text(
              isPresent
                  ? l10n.customerRowHintPresent
                  : l10n.customerRowHintAbsent,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MilkTypeBadge extends StatelessWidget {
  const _MilkTypeBadge({required this.type});

  final MilkType type;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(AppRadii.xs),
      ),
      child: Text(
        type.displayLabel,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
