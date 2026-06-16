import 'package:dairy_app/core/database/tables.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rate per litre column constant exists', () {
    expect(Tables.colRatePerLitre, 'rate_per_litre');
  });
}
