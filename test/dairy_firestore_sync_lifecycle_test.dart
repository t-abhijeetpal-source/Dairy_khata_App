import 'package:dairy_app/core/sync/dairy_firestore_sync.dart';
import 'package:dairy_app/data/models/milk_shift.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DairyFirestoreSync.disabled', () {
    test('isDisabled and empty snapshot getters', () {
      final s = DairyFirestoreSync.disabled();
      expect(s.isDisabled, isTrue);
      expect(s.allCustomers, isEmpty);
      expect(s.anyCustomerInDb, isFalse);
      expect(s.customersForShift(MilkShift.morning), isEmpty);
      expect(s.customersForShift(MilkShift.evening), isEmpty);
      expect(s.homeDeliveries(MilkShift.morning), isEmpty);
      expect(s.isHydrated, isFalse);
      expect(s.errorMessage, isNull);
    });

    test('start is idempotent and does not hydrate', () {
      final s = DairyFirestoreSync.disabled();
      s.start();
      s.start();
      expect(s.isHydrated, isFalse);
      expect(s.allCustomers, isEmpty);
    });

    test('stop and refreshFromServer are safe no-ops', () async {
      final s = DairyFirestoreSync.disabled();
      s.start();
      s.stop();
      await s.refreshFromServer();
      s.stop();
      expect(s.isDisabled, isTrue);
    });

    test('dispose after lifecycle does not throw', () {
      final s = DairyFirestoreSync.disabled();
      s.start();
      s.stop();
      s.dispose();
    });
  });
}
