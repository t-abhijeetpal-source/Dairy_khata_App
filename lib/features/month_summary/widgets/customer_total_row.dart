import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/utils/liters_display.dart';
import '../../../data/repository/dairy_repository.dart';
import '../../../l10n/app_localizations.dart';

class CustomerTotalRow extends StatelessWidget {
  const CustomerTotalRow({
    super.key,
    required this.row,
    this.onTap,
  });

  final MonthTotalRow row;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xxs,
      ),
      child: ListTile(
        title: Text(
          row.customerName,
          style: theme.textTheme.titleMedium,
        ),
        subtitle: Text(
          l10n.monthRowSubtitle(row.daysPresent, row.daysAbsent),
          style: theme.textTheme.bodySmall,
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xxs,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer.withValues(alpha: 0.7),
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: Text(
            '${formatLitersDisplay(row.totalLiters)} L',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
