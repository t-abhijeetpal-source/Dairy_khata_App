import 'package:dairy_app/data/models/customer.dart';
import 'package:dairy_app/data/models/milk_shift.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('fromMap reads rate_per_litre', () {
    final c = Customer.fromMap({
      'name': 'Ramesh',
      'created_at': '2026-01-01T00:00:00.000Z',
      'shift': 'morning',
      'milk_type': 'cow',
      'ledger_balance': 0,
      'rate_per_litre': 28,
    }, idOverride: 'id1');
    expect(c.ratePerLitre, 28);
  });

  test('toMap includes rate_per_litre', () {
    const c = Customer(
      id: 'id1',
      name: 'Ramesh',
      createdAt: '2026-01-01T00:00:00.000Z',
      shift: MilkShift.morning,
      ratePerLitre: 30,
    );
    expect(c.toMap()['rate_per_litre'], 30);
  });
}
