import 'package:dairy_app/core/database/tables.dart';
import 'package:dairy_app/core/sync/dairy_firestore_sync.dart';
import 'package:dairy_app/data/models/customer.dart';
import 'package:dairy_app/data/models/delivery.dart';
import 'package:dairy_app/data/models/milk_shift.dart';
import 'package:dairy_app/data/models/milk_type.dart';
import 'package:flutter_test/flutter_test.dart';

Customer _c(String id, String name, MilkShift shift) => Customer(
      id: id,
      name: name,
      createdAt: '2025-01-01T00:00:00.000Z',
      shift: shift,
      milkType: MilkType.cow,
    );

void main() {
  group('mergeDeliveriesForShift', () {
    test('filters by shift and sorts by customer name', () {
      final customers = [
        _c('a', 'Zed', MilkShift.morning),
        _c('b', 'Amy', MilkShift.morning),
        _c('c', 'Bob', MilkShift.evening),
      ];
      final deliveries = [
        Delivery(
          id: 'a__2025-01-01',
          customerId: 'a',
          date: '2025-01-01',
          liters: 1,
          status: Tables.statusPresent,
        ),
        Delivery(
          id: 'b__2025-01-01',
          customerId: 'b',
          date: '2025-01-01',
          liters: 2,
          status: Tables.statusPresent,
        ),
        Delivery(
          id: 'c__2025-01-01',
          customerId: 'c',
          date: '2025-01-01',
          liters: 3,
          status: Tables.statusPresent,
        ),
      ];
      final merged =
          mergeDeliveriesForShift(customers, MilkShift.morning, deliveries);
      expect(merged.length, 2);
      expect(merged[0].customerName, 'Amy');
      expect(merged[1].customerName, 'Zed');
    });

    test('excludes delivery for customer not in shift', () {
      final customers = [_c('a', 'Only', MilkShift.morning)];
      final deliveries = [
        Delivery(
          id: 'x__2025-01-01',
          customerId: 'other',
          date: '2025-01-01',
          liters: 1,
          status: Tables.statusPresent,
        ),
      ];
      final merged =
          mergeDeliveriesForShift(customers, MilkShift.morning, deliveries);
      expect(merged, isEmpty);
    });
  });
}
