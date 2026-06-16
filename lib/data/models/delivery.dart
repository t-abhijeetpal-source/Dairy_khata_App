import '../../core/database/tables.dart' show Tables;

class Delivery {
  /// Firestore document id (deterministic: `customerId__date` or placeholder).
  final String id;
  final String customerId;
  final String date;
  final double? liters;
  final String status; // 'present' | 'absent'
  final String? notes;

  const Delivery({
    required this.id,
    required this.customerId,
    required this.date,
    this.liters,
    required this.status,
    this.notes,
  });

  bool get isPresent => status == Tables.statusPresent;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'customer_id': customerId,
      'date': date,
      'liters': liters,
      'status': status,
      'notes': notes,
    };
  }

  static Delivery fromMap(Map<String, Object?> map, {String? idOverride}) {
    final rawId = idOverride ?? map['id'];
    final id = rawId == null
        ? ''
        : rawId is int
            ? rawId.toString()
            : rawId as String;
    final rawCid = map['customer_id'];
    final customerId = rawCid == null
        ? ''
        : rawCid is int
            ? rawCid.toString()
            : rawCid as String;
    return Delivery(
      id: id,
      customerId: customerId,
      date: map['date'] as String,
      liters: (map['liters'] as num?)?.toDouble(),
      status: map['status'] as String,
      notes: map['notes'] as String?,
    );
  }
}

/// Delivery with customer name for list UIs.
class DeliveryWithCustomer {
  final Delivery delivery;
  final String customerName;

  const DeliveryWithCustomer({
    required this.delivery,
    required this.customerName,
  });
}
