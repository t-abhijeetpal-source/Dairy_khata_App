import 'package:intl/intl.dart';

/// Date formatting and month range helpers. Stored format: yyyy-MM-dd.
class AppDateUtils {
  AppDateUtils._();

  static const String storageFormat = 'yyyy-MM-dd';

  static String toStorageDate(DateTime date) {
    return DateFormat(storageFormat).format(date);
  }

  static DateTime? parseStorageDate(String dateStr) {
    try {
      return DateFormat(storageFormat).parse(dateStr);
    } catch (_) {
      return null;
    }
  }

  /// Display format for headers, e.g. "1 May 2026"
  static String toDisplayDate(DateTime date) {
    return DateFormat('d MMM yyyy').format(date);
  }

  /// Month display, e.g. "May 2026"
  static String toDisplayMonth(int year, int month) {
    final d = DateTime(year, month, 1);
    return DateFormat('MMMM yyyy').format(d);
  }

  static String get firstDayOfMonth => storageFormat; // used as pattern for range
  static String lastDayOfMonth(int year, int month) {
    final last = DateTime(year, month + 1, 0);
    return toStorageDate(last);
  }

  static String firstDayOfMonthStr(int year, int month) {
    return toStorageDate(DateTime(year, month, 1));
  }
}
