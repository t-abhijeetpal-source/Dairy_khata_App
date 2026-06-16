import 'package:dairy_app/data/models/bill_settlement.dart';
import 'package:dairy_app/data/models/customer.dart';
import 'package:dairy_app/data/models/delivery.dart';
import 'package:dairy_app/data/models/ledger_entry.dart';
import 'package:dairy_app/data/models/milk_shift.dart';
import 'package:dairy_app/data/repository/dairy_repository.dart';

/// Minimal [DairyRepository] for widget tests (no Firebase).
class FakeDairyRepository extends DairyRepository {
  FakeDairyRepository() : super();
  @override
  Future<List<Customer>> getCustomers({MilkShift? shift}) async => [];

  @override
  Future<Customer?> getCustomerById(String id) async => null;

  @override
  Future<String> insertCustomer(Customer customer) async => 'fake';

  @override
  Future<void> updateCustomer(Customer customer) async {}

  @override
  Future<void> deleteCustomer(String id) async {}

  @override
  Future<int> getDeliveryCountForCustomer(String customerId) async => 0;

  @override
  Future<List<DeliveryWithCustomer>> getDeliveriesForDate(
    String date, {
    required MilkShift shift,
  }) async =>
      [];

  @override
  Future<void> upsertDelivery(Delivery delivery) async {}

  @override
  Future<void> deleteDelivery({
    required String customerId,
    required String date,
  }) async {}

  @override
  Future<void> upsertCustomerRate(
    String customerId,
    double ratePerLitre,
  ) async {}

  @override
  Future<List<MonthTotalRow>> getTotalsForDateRange(
    String startDate,
    String endDate, {
    required MilkShift shift,
  }) async =>
      [];

  @override
  Future<List<MonthTotalRow>> getMonthTotals(
    int year,
    int month, {
    required MilkShift shift,
  }) async =>
      [];

  @override
  Future<double> getTotalLitersForCustomerInRange(
    String customerId,
    String startDate,
    String endDate,
  ) async =>
      0;

  @override
  Future<List<Delivery>> getForCustomerAndMonth(
    String customerId,
    int year,
    int month,
  ) async =>
      [];

  @override
  Future<List<Delivery>> getDeliveriesForCustomerInRange(
    String customerId,
    String startDate,
    String endDate,
  ) async =>
      [];

  @override
  Future<List<Delivery>> getAllDeliveries() async => [];

  @override
  Future<({int applied, int skipped})> copyDeliveriesFromDateToDate({
    required String fromDate,
    required String toDate,
    required MilkShift shift,
    bool overwriteExisting = false,
  }) async =>
      (applied: 0, skipped: 0);

  @override
  Future<int> markAllPresentForDate({
    required String date,
    required MilkShift shift,
  }) async =>
      0;

  @override
  Future<void> recordBillSettlement(BillSettlementInput input) async {}

  @override
  Future<void> updateBillSettlementPaid(
    BillSettlementPaidUpdateInput input,
  ) async {}

  @override
  Future<List<LedgerEntry>> getLedgerEntries(
    String customerId, {
    int limit = 50,
  }) async =>
      [];

  @override
  Future<LedgerEntry?> getLedgerSettlementForPeriod(
    String customerId,
    String periodStart,
    String periodEnd,
  ) async =>
      null;
}
