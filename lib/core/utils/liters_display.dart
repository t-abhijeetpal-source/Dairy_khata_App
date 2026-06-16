/// Human-readable liters for UI (calendar, history, lists).
/// Uses up to 2 decimal places so values like 1.25 are not rounded to 1.3.
String formatLitersDisplay(double? liters) {
  if (liters == null || liters < 0) return '0';
  final s = liters.toStringAsFixed(2);
  if (s.endsWith('.00')) {
    return s.substring(0, s.length - 3);
  }
  if (s.endsWith('0')) {
    return s.substring(0, s.length - 1);
  }
  return s;
}
