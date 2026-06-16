import 'package:dairy_app/core/utils/ledger_money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LedgerMoney.roundRupees', () {
    test('rounds to two decimal places (toward nearest cent)', () {
      expect(LedgerMoney.roundRupees(123.456), 123.46);
      expect(LedgerMoney.roundRupees(123.454), 123.45);
      expect(LedgerMoney.roundRupees(0.005), 0.01);
      expect(LedgerMoney.roundRupees(0.004), 0.0);
    });

    test('identity for values already on cent grid', () {
      expect(LedgerMoney.roundRupees(0), 0);
      expect(LedgerMoney.roundRupees(100.25), 100.25);
      expect(LedgerMoney.roundRupees(-42.5), -42.5);
    });

    test('negative amounts', () {
      expect(LedgerMoney.roundRupees(-10.126), -10.13);
      expect(LedgerMoney.roundRupees(-10.124), -10.12);
    });

    test('large magnitudes', () {
      expect(LedgerMoney.roundRupees(999_999.991), 999_999.99);
    });
  });

  group('LedgerMoney.milkSubtotal', () {
    test('liters times rate then rounded', () {
      expect(LedgerMoney.milkSubtotal(100, 52.5), 5250.0);
      expect(LedgerMoney.milkSubtotal(12.345, 50.0), 617.25);
    });

    test('zero liters or zero rate', () {
      expect(LedgerMoney.milkSubtotal(0, 50), 0);
      expect(LedgerMoney.milkSubtotal(100, 0), 0);
      expect(LedgerMoney.milkSubtotal(0, 0), 0);
    });

    test('fractional liters', () {
      expect(LedgerMoney.milkSubtotal(33.33, 60), 1999.8);
    });
  });

  group('LedgerMoney.amountDue', () {
    test('no ledger balance: due equals milk', () {
      expect(LedgerMoney.amountDue(4990, 0), 4990);
    });

    test('credit (positive balance) reduces due', () {
      expect(LedgerMoney.amountDue(4990, 10), 4980);
      expect(LedgerMoney.amountDue(100, 100), 0);
    });

    test('debt (negative balance) increases due', () {
      expect(LedgerMoney.amountDue(5000, -50), 5050);
    });

    test('credit larger than milk yields negative due (carry-over model)', () {
      expect(LedgerMoney.amountDue(100, 150), -50);
    });

    test('rounds result to two decimals', () {
      expect(LedgerMoney.amountDue(10.555, 0), 10.56);
      expect(LedgerMoney.amountDue(100.001, 50.001), 50.0);
    });
  });

  group('LedgerMoney.ledgerAfterPayment', () {
    test('exact payment leaves balance unchanged', () {
      expect(
        LedgerMoney.ledgerAfterPayment(
          ledgerBefore: 10,
          amountDue: 4990,
          amountPaid: 4990,
        ),
        10,
      );
    });

    test('overpay increases credit (positive ledger)', () {
      expect(
        LedgerMoney.ledgerAfterPayment(
          ledgerBefore: 0,
          amountDue: 4990,
          amountPaid: 5000,
        ),
        10,
      );
    });

    test('underpay decreases balance (more debt)', () {
      expect(
        LedgerMoney.ledgerAfterPayment(
          ledgerBefore: 0,
          amountDue: 5000,
          amountPaid: 4950,
        ),
        -50,
      );
    });

    test('zero payment with positive due deepens debt', () {
      expect(
        LedgerMoney.ledgerAfterPayment(
          ledgerBefore: 0,
          amountDue: 3000,
          amountPaid: 0,
        ),
        -3000,
      );
    });

    test('payment while already in debt: reduces debt', () {
      expect(
        LedgerMoney.ledgerAfterPayment(
          ledgerBefore: -100,
          amountDue: 5000,
          amountPaid: 5000,
        ),
        -100,
      );
      expect(
        LedgerMoney.ledgerAfterPayment(
          ledgerBefore: -200,
          amountDue: 5000,
          amountPaid: 5200,
        ),
        0,
      );
    });

    test('payment while in credit: stacks more credit on overpay', () {
      const due = 4980.0; // already reduced by 10 credit
      expect(
        LedgerMoney.ledgerAfterPayment(
          ledgerBefore: 10,
          amountDue: due,
          amountPaid: 5000,
        ),
        30,
      );
    });

    test('rounds result', () {
      expect(
        LedgerMoney.ledgerAfterPayment(
          ledgerBefore: 0.005,
          amountDue: 100,
          amountPaid: 100,
        ),
        0.01,
      );
    });
  });

  group('LedgerMoney full settlement scenarios', () {
    test('two-period carry: overpay then next bill uses credit', () {
      const liters1 = 100.0;
      const rate = 49.9;
      final milk1 = LedgerMoney.milkSubtotal(liters1, rate);
      expect(milk1, 4990);

      const b0 = 0.0;
      final due1 = LedgerMoney.amountDue(milk1, b0);
      const paid1 = 5000.0;
      final b1 = LedgerMoney.ledgerAfterPayment(
        ledgerBefore: b0,
        amountDue: due1,
        amountPaid: paid1,
      );
      expect(b1, 10);

      final milk2 = LedgerMoney.milkSubtotal(liters1, rate);
      final due2 = LedgerMoney.amountDue(milk2, b1);
      expect(due2, 4980);
    });

    test('two-period carry: underpay then next bill adds arrears', () {
      const milk = 5000.0;
      const b0 = 0.0;
      final due1 = LedgerMoney.amountDue(milk, b0);
      const paid1 = 4950.0;
      final b1 = LedgerMoney.ledgerAfterPayment(
        ledgerBefore: b0,
        amountDue: due1,
        amountPaid: paid1,
      );
      expect(b1, -50);

      final due2 = LedgerMoney.amountDue(milk, b1);
      expect(due2, 5050);
    });

    test('invariant: newBalance equals oldBalance + paid - due', () {
      const cases = <(double, double, double)>[
        (0, 100, 100),
        (5, 200, 190),
        (-20, 1000, 980),
        (0, 0.33, 1),
      ];
      for (final (ledgerBefore, amountDue, amountPaid) in cases) {
        final after = LedgerMoney.ledgerAfterPayment(
          ledgerBefore: ledgerBefore,
          amountDue: amountDue,
          amountPaid: amountPaid,
        );
        final expected = LedgerMoney.roundRupees(
          ledgerBefore + (amountPaid - amountDue),
        );
        expect(after, expected, reason: 'ledgerBefore=$ledgerBefore');
      }
    });
  });

  group('month chain after correcting earlier payment (cascade model)', () {
    test('April amount due uses March closing as opening; edit March paid replumbs April', () {
      const ledgerBeforeMarch = 0.0;
      const dueMarch = 280.0;
      var marchClose = LedgerMoney.ledgerAfterPayment(
        ledgerBefore: ledgerBeforeMarch,
        amountDue: dueMarch,
        amountPaid: 300.0,
      );
      expect(marchClose, 20.0);

      const milkApril = 200.0;
      var dueApril = LedgerMoney.amountDue(milkApril, marchClose);
      expect(dueApril, 180.0);

      marchClose = LedgerMoney.ledgerAfterPayment(
        ledgerBefore: ledgerBeforeMarch,
        amountDue: dueMarch,
        amountPaid: 250.0,
      );
      expect(marchClose, -30.0);
      dueApril = LedgerMoney.amountDue(milkApril, marchClose);
      expect(dueApril, 230.0);
    });
  });
}
