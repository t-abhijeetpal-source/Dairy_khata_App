import '../../data/models/bill_settlement.dart';
import '../../data/models/customer.dart';
import '../../data/models/delivery.dart';
import '../../data/models/ledger_entry.dart';
import '../../data/models/milk_shift.dart';

class MonthTotalRow {
  final String customerId;
  final String customerName;
  final double totalLiters;
  final int daysPresent;
  final int daysAbsent;

  MonthTotalRow({
    required this.customerId,
    required this.customerName,
    required this.totalLiters,
    required this.daysPresent,
    required this.daysAbsent,
  });
}

/// Cloud-backed dairy data API (implemented by [FirestoreDairyRepository]).
abstract class DairyRepository {
  DairyRepository();

  /// Deterministic Firestore delivery document id.
  static String deliveryDocId(String customerId, String date) =>
      '${customerId}__$date';

  // ---------- Customers ----------

  Future<List<Customer>> getCustomers({MilkShift? shift});

  Future<Customer?> getCustomerById(String id);

  Future<String> insertCustomer(Customer customer);

  Future<void> updateCustomer(Customer customer);

  Future<void> deleteCustomer(String id);

  Future<int> getDeliveryCountForCustomer(String customerId);

  // ---------- Deliveries ----------

  /// [date] in yyyy-MM-dd format.
  Future<List<DeliveryWithCustomer>> getDeliveriesForDate(
    String date, {
    required MilkShift shift,
  });

  Future<void> upsertDelivery(Delivery delivery);

  /// Removes a single delivery row for [customerId] on [date] (`yyyy-MM-dd`).
  Future<void> deleteDelivery({
    required String customerId,
    required String date,
  });

  /// Persists per-customer milk rate to Firestore for voice bill queries.
  Future<void> upsertCustomerRate(String customerId, double ratePerLitre);

  /// Inclusive [startDate]–[endDate] in `yyyy-MM-dd`.
  Future<List<MonthTotalRow>> getTotalsForDateRange(
    String startDate,
    String endDate, {
    required MilkShift shift,
  });

  Future<List<MonthTotalRow>> getMonthTotals(
    int year,
    int month, {
    required MilkShift shift,
  });

  Future<double> getTotalLitersForCustomerInRange(
    String customerId,
    String startDate,
    String endDate,
  );

  Future<List<Delivery>> getForCustomerAndMonth(
    String customerId,
    int year,
    int month,
  );

  /// Inclusive [startDate]–[endDate] in `yyyy-MM-dd`, ordered by date.
  Future<List<Delivery>> getDeliveriesForCustomerInRange(
    String customerId,
    String startDate,
    String endDate,
  );

  Future<List<Delivery>> getAllDeliveries();

  Future<({int applied, int skipped})> copyDeliveriesFromDateToDate({
    required String fromDate,
    required String toDate,
    required MilkShift shift,
    bool overwriteExisting = false,
  });

  Future<int> markAllPresentForDate({
    required String date,
    required MilkShift shift,
  });

  // ---------- Ledger / bill settlements ----------

  Future<void> recordBillSettlement(BillSettlementInput input);

  Future<void> updateBillSettlementPaid(
    BillSettlementPaidUpdateInput input,
  );

  Future<List<LedgerEntry>> getLedgerEntries(
    String customerId, {
    int limit = 50,
  });

  Future<LedgerEntry?> getLedgerSettlementForPeriod(
    String customerId,
    String periodStart,
    String periodEnd,
  );
}
