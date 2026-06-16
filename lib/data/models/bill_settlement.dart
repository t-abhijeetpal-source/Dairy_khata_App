/// Input for [DairyRepository.recordBillSettlement].
class BillSettlementInput {
  const BillSettlementInput({
    required this.customerId,
    required this.periodStart,
    required this.periodEnd,
    required this.periodKind,
    required this.totalLiters,
    required this.ratePerLitre,
    required this.amountPaidRupees,
    this.note,
  });

  final String customerId;
  final String periodStart;
  final String periodEnd;

  /// `'month'` or `'custom'`.
  final String periodKind;
  final double totalLiters;
  final double ratePerLitre;
  final double amountPaidRupees;
  final String? note;
}

/// Updates [amountPaidRupees] on an existing settlement; recalculates closing ledger and adjusts the customer balance.
class BillSettlementPaidUpdateInput {
  const BillSettlementPaidUpdateInput({
    required this.customerId,
    required this.periodStart,
    required this.periodEnd,
    required this.amountPaidRupees,
  });

  final String customerId;
  final String periodStart;
  final String periodEnd;
  final double amountPaidRupees;
}
