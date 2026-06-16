import 'milk_shift.dart';
import 'milk_type.dart';

const Object _kCopyUnset = Object();

class Customer {
  /// Firestore document id (or placeholder `''` before insert).
  final String id;
  final String name;
  final String? phone;
  final String? address;
  final String createdAt;
  final MilkShift shift;
  final MilkType milkType;

  /// Carry-forward balance: positive = credit (reduces next bill), negative = debt.
  final double ledgerBalanceRupees;

  /// Optional rate per litre synced to Firestore for server-side bill queries.
  final double ratePerLitre;

  const Customer({
    required this.id,
    required this.name,
    this.phone,
    this.address,
    required this.createdAt,
    this.shift = MilkShift.morning,
    this.milkType = MilkType.cow,
    this.ledgerBalanceRupees = 0,
    this.ratePerLitre = 0,
  });

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'address': address,
      'created_at': createdAt,
      'shift': shift.toStorage(),
      'milk_type': milkType.toStorage(),
      'ledger_balance': ledgerBalanceRupees,
      'rate_per_litre': ratePerLitre,
    };
  }

  static Customer fromMap(Map<String, Object?> map, {String? idOverride}) {
    final rawId = idOverride ?? map['id'];
    final id = rawId == null
        ? ''
        : rawId is int
            ? rawId.toString()
            : rawId as String;
    final lb = map['ledger_balance'];
    final ledger = lb == null
        ? 0.0
        : lb is int
            ? lb.toDouble()
            : (lb as num).toDouble();
    final rp = map['rate_per_litre'];
    final rate = rp == null
        ? 0.0
        : rp is int
            ? rp.toDouble()
            : (rp as num).toDouble();
    return Customer(
      id: id,
      name: map['name'] as String,
      phone: map['phone'] as String?,
      address: map['address'] as String?,
      createdAt: map['created_at'] as String,
      shift: MilkShift.fromStorage(map['shift'] as String?),
      milkType: MilkType.fromStorage(map['milk_type'] as String?),
      ledgerBalanceRupees: ledger,
      ratePerLitre: rate,
    );
  }

  Customer copyWith({
    String? id,
    String? name,
    Object? phone = _kCopyUnset,
    Object? address = _kCopyUnset,
    String? createdAt,
    MilkShift? shift,
    MilkType? milkType,
    double? ledgerBalanceRupees,
    double? ratePerLitre,
  }) {
    return Customer(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: identical(phone, _kCopyUnset) ? this.phone : phone as String?,
      address:
          identical(address, _kCopyUnset) ? this.address : address as String?,
      createdAt: createdAt ?? this.createdAt,
      shift: shift ?? this.shift,
      milkType: milkType ?? this.milkType,
      ledgerBalanceRupees: ledgerBalanceRupees ?? this.ledgerBalanceRupees,
      ratePerLitre: ratePerLitre ?? this.ratePerLitre,
    );
  }
}
