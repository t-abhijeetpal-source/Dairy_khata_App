/// One recorded bill settlement row (Firestore `ledger_entries` document).
class LedgerEntry {
  const LedgerEntry({
    required this.id,
    required this.customerId,
    required this.createdAt,
    required this.periodStart,
    required this.periodEnd,
    required this.periodKind,
    required this.totalLiters,
    required this.ratePerLitre,
    required this.milkSubtotalRupees,
    required this.ledgerBeforeRupees,
    required this.ledgerAfterRupees,
    required this.amountDueRupees,
    required this.amountPaidRupees,
    required this.deltaRupees,
    this.note,
  });

  final String id;
  final String customerId;
  final String createdAt;
  final String periodStart;
  final String periodEnd;
  final String periodKind;
  final double totalLiters;
  final double ratePerLitre;
  final double milkSubtotalRupees;
  final double ledgerBeforeRupees;
  final double ledgerAfterRupees;
  final double amountDueRupees;
  final double amountPaidRupees;
  final double deltaRupees;
  final String? note;

  static LedgerEntry fromFirestore(
    String id,
    String customerId,
    Map<String, dynamic> data,
  ) {
    return LedgerEntry(
      id: id,
      customerId: customerId,
      createdAt: data['created_at'] as String? ?? '',
      periodStart: data['period_start'] as String? ?? '',
      periodEnd: data['period_end'] as String? ?? '',
      periodKind: data['period_kind'] as String? ?? 'custom',
      totalLiters: (data['total_liters'] as num?)?.toDouble() ?? 0,
      ratePerLitre: (data['rate_per_litre'] as num?)?.toDouble() ?? 0,
      milkSubtotalRupees:
          (data['milk_subtotal_rupees'] as num?)?.toDouble() ?? 0,
      ledgerBeforeRupees:
          (data['ledger_before'] as num?)?.toDouble() ?? 0,
      ledgerAfterRupees: (data['ledger_after'] as num?)?.toDouble() ?? 0,
      amountDueRupees: (data['amount_due_rupees'] as num?)?.toDouble() ?? 0,
      amountPaidRupees: (data['amount_paid_rupees'] as num?)?.toDouble() ?? 0,
      deltaRupees: (data['delta_rupees'] as num?)?.toDouble() ?? 0,
      note: data['note'] as String?,
    );
  }
}

/// Thrown when a settlement for the same [periodStart]/[periodEnd] already exists.
class DuplicateBillSettlementException implements Exception {
  DuplicateBillSettlementException(this.message);
  final String message;

  @override
  String toString() => message;
}
