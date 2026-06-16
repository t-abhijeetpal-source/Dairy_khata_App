/// Rupees rounding and bill/ledger arithmetic (carry-forward balance).
abstract final class LedgerMoney {
  LedgerMoney._();

  static double roundRupees(double x) => (x * 100).round() / 100;

  /// `liters * rate`, rounded.
  static double milkSubtotal(double liters, double ratePerLitre) =>
      roundRupees(liters * ratePerLitre);

  /// `milkSubtotal - ledgerBalance` where positive [ledgerBalance] is credit.
  static double amountDue(double milkSubtotal, double ledgerBalanceRupees) =>
      roundRupees(milkSubtotal - ledgerBalanceRupees);

  /// After recording payment: `ledgerBefore + (paid - due)`.
  static double ledgerAfterPayment({
    required double ledgerBefore,
    required double amountDue,
    required double amountPaid,
  }) =>
      roundRupees(ledgerBefore + (amountPaid - amountDue));
}
