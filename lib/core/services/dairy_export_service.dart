import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/models/customer.dart';
import '../../data/models/delivery.dart';
import '../../data/repository/dairy_repository.dart';

/// Read-only export helpers. Never deletes or modifies the live database.
class DairyExportService {
  DairyExportService._();

  /// Escapes a field for CSV (RFC-style quoting).
  static String escapeCsvField(String? value) {
    if (value == null || value.isEmpty) return '';
    if (value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  static String buildCustomersCsv(List<Customer> customers) {
    final buf = StringBuffer();
    buf.writeln(
      'id,name,phone,address,created_at,shift,milk_type,ledger_balance',
    );
    for (final c in customers) {
      buf.writeln([
        c.id,
        escapeCsvField(c.name),
        escapeCsvField(c.phone),
        escapeCsvField(c.address),
        escapeCsvField(c.createdAt),
        escapeCsvField(c.shift.toStorage()),
        escapeCsvField(c.milkType.toStorage()),
        c.ledgerBalanceRupees.toStringAsFixed(2),
      ].join(','));
    }
    return buf.toString();
  }

  static String buildDeliveriesCsv(List<Delivery> deliveries) {
    final buf = StringBuffer();
    buf.writeln('id,customer_id,date,liters,status,notes');
    for (final d in deliveries) {
      buf.writeln([
        d.id,
        d.customerId,
        escapeCsvField(d.date),
        d.liters?.toString() ?? '',
        escapeCsvField(d.status),
        escapeCsvField(d.notes),
      ].join(','));
    }
    return buf.toString();
  }

  /// Writes two CSV files to a temp directory and opens the system share sheet.
  static Future<void> shareCsvExport(DairyRepository repo) async {
    final customers = await repo.getCustomers();
    final deliveries = await repo.getAllDeliveries();
    final dir = await getTemporaryDirectory();
    final stamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final customersFile = File('${dir.path}/dairy_customers_$stamp.csv');
    final deliveriesFile = File('${dir.path}/dairy_deliveries_$stamp.csv');
    await customersFile.writeAsString(buildCustomersCsv(customers));
    await deliveriesFile.writeAsString(buildDeliveriesCsv(deliveries));
    await Share.shareXFiles(
      [
        XFile(customersFile.path, mimeType: 'text/csv', name: 'dairy_customers_$stamp.csv'),
        XFile(deliveriesFile.path, mimeType: 'text/csv', name: 'dairy_deliveries_$stamp.csv'),
      ],
      subject: 'Dairy app data export',
      text: 'CSV export: customers and deliveries (read-only backup).',
    );
  }
}
