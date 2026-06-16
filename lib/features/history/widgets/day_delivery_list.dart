import 'package:flutter/material.dart';

import '../../../core/theme/theme.dart';
import '../../../core/utils/liters_display.dart';
import '../../../data/models/delivery.dart';
import '../../../l10n/app_localizations.dart';

class DayDeliveryList extends StatelessWidget {
  const DayDeliveryList({
    super.key,
    required this.items,
  });

  final List<DeliveryWithCustomer> items;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (items.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'No deliveries recorded for this date.',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md - 4,
        vertical: AppSpacing.xs,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 4),
          child: ListTile(
            title: Text(item.customerName),
            trailing: item.delivery.isPresent
                ? Text(
                    '${formatLitersDisplay(item.delivery.liters)} L',
                    style: Theme.of(context).textTheme.titleMedium,
                  )
                : Chip(
                    label: Text(l10n.customerAbsent),
                    avatar: Icon(
                      Icons.person_off_outlined,
                      size: 18,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
          ),
        );
      },
    );
  }
}
