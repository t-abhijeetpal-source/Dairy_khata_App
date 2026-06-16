import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../data/models/customer.dart';

class CustomerListTile extends StatelessWidget {
  const CustomerListTile({
    super.key,
    required this.customer,
    required this.onTap,
    required this.onEdit,
    required this.onBill,
    required this.onDelete,
  });

  final Customer customer;
  /// Opens delivery calendar for this customer.
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onBill;
  final VoidCallback onDelete;

  static String? _subtitleText(Customer customer) {
    final parts = <String>[];
    parts.add('${customer.shift.displayLabel} route');
    if (customer.phone != null && customer.phone!.isNotEmpty) {
      parts.add(customer.phone!);
    }
    if (customer.address != null && customer.address!.isNotEmpty) {
      parts.add(customer.address!);
    }
    return parts.join('\n');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        leading: CircleAvatar(
          backgroundColor: scheme.primaryContainer,
          foregroundColor: scheme.onPrimaryContainer,
          child: Text(
            customer.name.isNotEmpty ? customer.name[0].toUpperCase() : '?',
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          customer.name,
          style: theme.textTheme.titleMedium,
        ),
        subtitle: Text(
          _subtitleText(customer)!,
          maxLines: 4,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              style: IconButton.styleFrom(
                foregroundColor: scheme.primary,
              ),
              onPressed: onEdit,
              tooltip: 'Edit customer',
            ),
            IconButton(
              icon: const Icon(Icons.receipt_long_outlined),
              style: IconButton.styleFrom(
                foregroundColor: scheme.primary,
              ),
              onPressed: onBill,
              tooltip: 'Bill',
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline),
              style: IconButton.styleFrom(
                foregroundColor: scheme.error,
              ),
              onPressed: onDelete,
              tooltip: 'Delete',
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
