import 'package:dairy_app/data/repository/dairy_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DairyRepository.deliveryDocId', () {
    test('joins customer id and date with double underscore', () {
      expect(
        DairyRepository.deliveryDocId('abc123', '2025-06-07'),
        'abc123__2025-06-07',
      );
    });

    test('is stable for same inputs', () {
      const id = 'cust';
      const date = '2024-01-15';
      expect(
        DairyRepository.deliveryDocId(id, date),
        DairyRepository.deliveryDocId(id, date),
      );
    });
  });
}
