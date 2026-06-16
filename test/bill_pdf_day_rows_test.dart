import 'package:dairy_app/core/database/tables.dart';
import 'package:dairy_app/core/utils/bill_pdf_day_rows.dart';
import 'package:dairy_app/data/models/delivery.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('buildBillPdfDayRows covers inclusive range with present, absent, no entry', () {
    final deliveries = [
      Delivery(
        id: '1',
        customerId: '1',
        date: '2026-03-01',
        liters: 2,
        status: Tables.statusPresent,
        notes: null,
      ),
      Delivery(
        id: '2',
        customerId: '1',
        date: '2026-03-02',
        liters: null,
        status: Tables.statusAbsent,
        notes: null,
      ),
    ];
    final s = buildBillPdfDayRows(
      startDateStr: '2026-03-01',
      endDateStr: '2026-03-03',
      deliveries: deliveries,
    );
    expect(s.rows.length, 3);
    expect(s.rows[0].valueText, '2.00 L');
    expect(s.rows[1].valueText, 'Not delivered');
    expect(s.rows[2].valueText, 'No entry');
    expect(s.presentDays, 1);
    expect(s.absentDays, 1);
    expect(s.noEntryDays, 1);
  });

  test('buildBillPdfDayRows swaps inverted range', () {
    final s = buildBillPdfDayRows(
      startDateStr: '2026-03-02',
      endDateStr: '2026-03-01',
      deliveries: [],
    );
    expect(s.rows.length, 2);
    expect(s.noEntryDays, 2);
  });

  test('splitDayRowsForPdf puts extra row in left column when odd', () {
    final rows = List.generate(
      5,
      (i) => BillPdfDayRow(dateLabel: '$i', valueText: 'x'),
    );
    final parts = splitDayRowsForPdf(rows);
    expect(parts.$1.length, 3);
    expect(parts.$2.length, 2);
  });

  test('splitDayRowsForPdf empty', () {
    final parts = splitDayRowsForPdf([]);
    expect(parts.$1, isEmpty);
    expect(parts.$2, isEmpty);
  });

  test('invalid start date returns empty summary', () {
    final s = buildBillPdfDayRows(
      startDateStr: 'bad',
      endDateStr: '2026-03-01',
      deliveries: [],
    );
    expect(s.isEmpty, isTrue);
  });

  test('present with zero liters shows 0.00 L', () {
    final deliveries = [
      Delivery(
        id: '1',
        customerId: '1',
        date: '2026-01-01',
        liters: 0,
        status: Tables.statusPresent,
        notes: null,
      ),
    ];
    final s = buildBillPdfDayRows(
      startDateStr: '2026-01-01',
      endDateStr: '2026-01-01',
      deliveries: deliveries,
    );
    expect(s.rows.single.valueText, '0.00 L');
    expect(s.presentDays, 1);
  });
}
