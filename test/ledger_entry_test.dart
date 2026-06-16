import 'package:dairy_app/data/models/ledger_entry.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LedgerEntry.fromFirestore', () {
    test('parses full document map', () {
      final e = LedgerEntry.fromFirestore('2025-01-01__2025-01-31', 'cust1', {
        'created_at': '2025-02-01T10:00:00.000Z',
        'period_start': '2025-01-01',
        'period_end': '2025-01-31',
        'period_kind': 'month',
        'total_liters': 100.5,
        'rate_per_litre': 49.9,
        'milk_subtotal_rupees': 4990.0,
        'ledger_before': 10.0,
        'ledger_after': 20.0,
        'amount_due_rupees': 4980.0,
        'amount_paid_rupees': 5000.0,
        'delta_rupees': 20.0,
        'note': 'Cash',
      });

      expect(e.id, '2025-01-01__2025-01-31');
      expect(e.customerId, 'cust1');
      expect(e.createdAt, '2025-02-01T10:00:00.000Z');
      expect(e.periodStart, '2025-01-01');
      expect(e.periodEnd, '2025-01-31');
      expect(e.periodKind, 'month');
      expect(e.totalLiters, 100.5);
      expect(e.ratePerLitre, 49.9);
      expect(e.milkSubtotalRupees, 4990);
      expect(e.ledgerBeforeRupees, 10);
      expect(e.ledgerAfterRupees, 20);
      expect(e.amountDueRupees, 4980);
      expect(e.amountPaidRupees, 5000);
      expect(e.deltaRupees, 20);
      expect(e.note, 'Cash');
    });

    test('uses defaults for missing numeric and string fields', () {
      final e = LedgerEntry.fromFirestore('id1', 'c', {});

      expect(e.createdAt, '');
      expect(e.periodStart, '');
      expect(e.periodEnd, '');
      expect(e.periodKind, 'custom');
      expect(e.totalLiters, 0);
      expect(e.ratePerLitre, 0);
      expect(e.milkSubtotalRupees, 0);
      expect(e.ledgerBeforeRupees, 0);
      expect(e.ledgerAfterRupees, 0);
      expect(e.amountDueRupees, 0);
      expect(e.amountPaidRupees, 0);
      expect(e.deltaRupees, 0);
      expect(e.note, isNull);
    });

    test('accepts int values from JSON-style maps', () {
      final e = LedgerEntry.fromFirestore('x', 'y', {
        'total_liters': 100,
        'rate_per_litre': 50,
        'milk_subtotal_rupees': 5000,
        'ledger_before': 0,
        'ledger_after': -25,
        'amount_due_rupees': 5000,
        'amount_paid_rupees': 4975,
        'delta_rupees': -25,
      });

      expect(e.totalLiters, 100.0);
      expect(e.ratePerLitre, 50.0);
      expect(e.ledgerAfterRupees, -25.0);
      expect(e.deltaRupees, -25.0);
    });

    test('note omitted stays null', () {
      final e = LedgerEntry.fromFirestore('x', 'y', {'period_kind': 'custom'});
      expect(e.note, isNull);
    });
  });

  group('DuplicateBillSettlementException', () {
    test('carries message and implements Exception', () {
      const msg = 'duplicate';
      final ex = DuplicateBillSettlementException(msg);
      expect(ex, isA<Exception>());
      expect(ex.message, msg);
      expect(ex.toString(), msg);
    });
  });
}
