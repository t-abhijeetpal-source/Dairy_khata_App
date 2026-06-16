import '../database/tables.dart';
import '../../data/models/delivery.dart';
import 'date_utils.dart';

/// One row in the bill PDF daily table: display date and liters / not delivered / No entry.
class BillPdfDayRow {
  const BillPdfDayRow({
    required this.dateLabel,
    required this.valueText,
  });

  final String dateLabel;
  final String valueText;
}

/// Day-wise rows for the PDF plus counts for the summary line.
class BillPdfDayRowsSummary {
  const BillPdfDayRowsSummary({
    required this.rows,
    required this.presentDays,
    required this.absentDays,
    required this.noEntryDays,
  });

  final List<BillPdfDayRow> rows;
  final int presentDays;
  final int absentDays;
  final int noEntryDays;

  static const BillPdfDayRowsSummary empty = BillPdfDayRowsSummary(
    rows: [],
    presentDays: 0,
    absentDays: 0,
    noEntryDays: 0,
  );

  bool get isEmpty => rows.isEmpty;
}

/// Builds one row per calendar day in [startDateStr]–[endDateStr] (inclusive, yyyy-MM-dd).
BillPdfDayRowsSummary buildBillPdfDayRows({
  required String startDateStr,
  required String endDateStr,
  required List<Delivery> deliveries,
  String textAbsent = 'Not delivered',
  String textNoEntry = 'No entry',
}) {
  final parsedStart = AppDateUtils.parseStorageDate(startDateStr);
  final parsedEnd = AppDateUtils.parseStorageDate(endDateStr);
  if (parsedStart == null || parsedEnd == null) {
    return BillPdfDayRowsSummary.empty;
  }
  var start = DateTime(
    parsedStart.year,
    parsedStart.month,
    parsedStart.day,
  );
  var end = DateTime(
    parsedEnd.year,
    parsedEnd.month,
    parsedEnd.day,
  );
  if (end.isBefore(start)) {
    final t = start;
    start = end;
    end = t;
  }

  final byDate = {for (final d in deliveries) d.date: d};
  final rows = <BillPdfDayRow>[];
  var present = 0;
  var absent = 0;
  var noEntry = 0;

  for (var d = start; !d.isAfter(end); d = d.add(const Duration(days: 1))) {
    final key = AppDateUtils.toStorageDate(d);
    final dateLabel = AppDateUtils.toDisplayDate(d);
    final del = byDate[key];
    if (del == null) {
      rows.add(BillPdfDayRow(dateLabel: dateLabel, valueText: textNoEntry));
      noEntry++;
    } else if (del.status == Tables.statusAbsent) {
      rows.add(BillPdfDayRow(dateLabel: dateLabel, valueText: textAbsent));
      absent++;
    } else {
      final liters = del.liters ?? 0.0;
      rows.add(
        BillPdfDayRow(
          dateLabel: dateLabel,
          valueText: '${liters.toStringAsFixed(2)} L',
        ),
      );
      present++;
    }
  }

  return BillPdfDayRowsSummary(
    rows: rows,
    presentDays: present,
    absentDays: absent,
    noEntryDays: noEntry,
  );
}

/// First column gets [mid] rows with `mid = (n + 1) ~/ 2` when [rows] is non-empty.
(List<BillPdfDayRow>, List<BillPdfDayRow>) splitDayRowsForPdf(
  List<BillPdfDayRow> rows,
) {
  if (rows.isEmpty) {
    return (<BillPdfDayRow>[], <BillPdfDayRow>[]);
  }
  final mid = (rows.length + 1) ~/ 2;
  return (rows.sublist(0, mid), rows.sublist(mid));
}
