import 'package:dairy_app/core/utils/ledger_money.dart';
import 'package:dairy_app/data/repository/firestore_dairy_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('replaySettlementChain', () {
    test('recomputes later months when an earlier close changes', () {
      final chain = [
        SettlementSnapshot(
          periodStart: '2025-03-01',
          periodEnd: '2025-03-31',
          totalLiters: 10,
          ratePerLitre: 28,
          amountPaidRupees: 300,
          ledgerBeforeRupees: 0,
        ),
        SettlementSnapshot(
          periodStart: '2025-04-01',
          periodEnd: '2025-04-30',
          totalLiters: 12,
          ratePerLitre: 28,
          amountPaidRupees: 336,
          ledgerBeforeRupees: 20,
        ),
      ];

      final updated = replaySettlementChain(chain, editIndex: 0);

      expect(updated[0].ledgerAfterRupees, 20);
      expect(updated[1].ledgerBeforeRupees, 20);
      final aprilMilk = LedgerMoney.milkSubtotal(12, 28);
      final aprilDue = LedgerMoney.amountDue(aprilMilk, 20);
      expect(updated[1].amountDueRupees, aprilDue);
      expect(updated[1].ledgerAfterRupees,
          LedgerMoney.ledgerAfterPayment(
            ledgerBefore: 20,
            amountDue: aprilDue,
            amountPaid: 336,
          ));
    });

    test('returns empty list for empty input', () {
      expect(replaySettlementChain([], editIndex: 0), isEmpty);
    });
  });
}
