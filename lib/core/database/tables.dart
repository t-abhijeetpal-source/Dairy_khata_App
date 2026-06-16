/// Table and column name constants for SQLite schema.
class Tables {
  Tables._();

  static const String customers = 'customers';
  static const String deliveries = 'deliveries';

  // customers columns
  static const String colId = 'id';
  static const String colName = 'name';
  static const String colPhone = 'phone';
  static const String colAddress = 'address';
  static const String colCreatedAt = 'created_at';
  static const String colShift = 'shift';
  static const String colMilkType = 'milk_type';
  /// Positive = customer credit (reduces next bill); negative = debt.
  static const String colLedgerBalance = 'ledger_balance';
  /// Optional per-customer milk rate (rupees/litre) for voice bill queries.
  static const String colRatePerLitre = 'rate_per_litre';

  // deliveries columns
  static const String colCustomerId = 'customer_id';
  static const String colDate = 'date';
  static const String colLiters = 'liters';
  static const String colStatus = 'status';
  static const String colNotes = 'notes';

  static const String statusPresent = 'present';
  static const String statusAbsent = 'absent';
}
