import 'package:dairy_app/core/utils/liters_display.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('formatLitersDisplay', () {
    test('preserves two decimal places for 1.25', () {
      expect(formatLitersDisplay(1.25), '1.25');
    });

    test('trims trailing zeros', () {
      expect(formatLitersDisplay(2.0), '2');
      expect(formatLitersDisplay(1.5), '1.5');
      expect(formatLitersDisplay(1.20), '1.2');
    });

    test('null and negative', () {
      expect(formatLitersDisplay(null), '0');
      expect(formatLitersDisplay(-1), '0');
    });
  });
}
