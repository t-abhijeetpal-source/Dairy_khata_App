import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/database/tables.dart';
import '../../core/sync/dairy_firestore_sync.dart';
import '../../core/utils/date_utils.dart';
import '../../core/utils/ledger_money.dart';
import '../models/bill_settlement.dart';
import '../models/customer.dart';
import '../models/delivery.dart';
import '../models/ledger_entry.dart';
import '../models/milk_shift.dart';
import 'dairy_repository.dart';

/// In-memory snapshot used when replaying settlement chains after edits.
class SettlementSnapshot {
  SettlementSnapshot({
    required this.periodStart,
    required this.periodEnd,
    required this.totalLiters,
    required this.ratePerLitre,
    required this.amountPaidRupees,
    required this.ledgerBeforeRupees,
    this.milkSubtotalRupees = 0,
    this.amountDueRupees = 0,
    this.ledgerAfterRupees = 0,
    this.deltaRupees = 0,
  });

  final String periodStart;
  final String periodEnd;
  final double totalLiters;
  final double ratePerLitre;
  final double amountPaidRupees;
  final double ledgerBeforeRupees;
  final double milkSubtotalRupees;
  final double amountDueRupees;
  final double ledgerAfterRupees;
  final double deltaRupees;

  SettlementSnapshot copyWithComputed({
    required double ledgerBefore,
    required double milkSubtotal,
    required double amountDue,
    required double ledgerAfter,
    required double delta,
  }) {
    return SettlementSnapshot(
      periodStart: periodStart,
      periodEnd: periodEnd,
      totalLiters: totalLiters,
      ratePerLitre: ratePerLitre,
      amountPaidRupees: amountPaidRupees,
      ledgerBeforeRupees: ledgerBefore,
      milkSubtotalRupees: milkSubtotal,
      amountDueRupees: amountDue,
      ledgerAfterRupees: ledgerAfter,
      deltaRupees: delta,
    );
  }

  SettlementSnapshot withPaid(double paid) {
    return SettlementSnapshot(
      periodStart: periodStart,
      periodEnd: periodEnd,
      totalLiters: totalLiters,
      ratePerLitre: ratePerLitre,
      amountPaidRupees: paid,
      ledgerBeforeRupees: ledgerBeforeRupees,
      milkSubtotalRupees: milkSubtotalRupees,
      amountDueRupees: amountDueRupees,
      ledgerAfterRupees: ledgerAfterRupees,
      deltaRupees: deltaRupees,
    );
  }
}

/// Recomputes [ledgerBefore], [amountDue], [ledgerAfter], and [delta] from
/// [editIndex] through the end of [chain].
List<SettlementSnapshot> replaySettlementChain(
  List<SettlementSnapshot> chain, {
  required int editIndex,
}) {
  if (chain.isEmpty) return const [];
  final out = <SettlementSnapshot>[];
  for (var i = 0; i < chain.length; i++) {
    if (i < editIndex) {
      out.add(chain[i]);
      continue;
    }
    final snap = chain[i];
    final opening = i == 0 ? snap.ledgerBeforeRupees : out[i - 1].ledgerAfterRupees;
    final milk = LedgerMoney.milkSubtotal(snap.totalLiters, snap.ratePerLitre);
    final due = LedgerMoney.amountDue(milk, opening);
    final close = LedgerMoney.ledgerAfterPayment(
      ledgerBefore: opening,
      amountDue: due,
      amountPaid: snap.amountPaidRupees,
    );
    final delta = LedgerMoney.roundRupees(snap.amountPaidRupees - due);
    out.add(
      snap.copyWithComputed(
        ledgerBefore: opening,
        milkSubtotal: milk,
        amountDue: due,
        ledgerAfter: close,
        delta: delta,
      ),
    );
  }
  return out;
}

class FirestoreDairyRepository extends DairyRepository {
  FirestoreDairyRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String? get _uid => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _userRef(String uid) =>
      _firestore.collection('users').doc(uid);

  CollectionReference<Map<String, dynamic>> _customersCol(String uid) =>
      _userRef(uid).collection('customers');

  CollectionReference<Map<String, dynamic>> _deliveriesCol(String uid) =>
      _userRef(uid).collection('deliveries');

  CollectionReference<Map<String, dynamic>> _ledgerCol(
    String uid,
    String customerId,
  ) =>
      _customersCol(uid).doc(customerId).collection('ledger_entries');

  String _requireUid() {
    final uid = _uid;
    if (uid == null) {
      throw StateError('Not signed in');
    }
    return uid;
  }

  static bool _isOfflineFallbackError(FirebaseException e) {
    const codes = {
      'unavailable',
      'deadline-exceeded',
      'failed-precondition',
    };
    return codes.contains(e.code);
  }

  Future<DocumentSnapshot<Map<String, dynamic>>> _getDocOfflineAware(
    DocumentReference<Map<String, dynamic>> ref,
  ) async {
    try {
      return await ref.get(const GetOptions(source: Source.serverAndCache));
    } on FirebaseException catch (e) {
      if (_isOfflineFallbackError(e)) {
        return ref.get(const GetOptions(source: Source.cache));
      }
      rethrow;
    }
  }

  Future<QuerySnapshot<Map<String, dynamic>>> _getQueryOfflineAware(
    Query<Map<String, dynamic>> query,
  ) async {
    try {
      return await query.get(const GetOptions(source: Source.serverAndCache));
    } on FirebaseException catch (e) {
      if (_isOfflineFallbackError(e)) {
        return query.get(const GetOptions(source: Source.cache));
      }
      rethrow;
    }
  }

  Map<String, Object?> _customerPayload(Customer customer) => {
        Tables.colName: customer.name,
        Tables.colPhone: customer.phone,
        Tables.colAddress: customer.address,
        Tables.colCreatedAt: customer.createdAt,
        Tables.colShift: customer.shift.toStorage(),
        Tables.colMilkType: customer.milkType.toStorage(),
        Tables.colLedgerBalance: customer.ledgerBalanceRupees,
        if (customer.ratePerLitre > 0)
          Tables.colRatePerLitre: customer.ratePerLitre,
      };

  Map<String, Object?> _deliveryPayload(Delivery delivery) => {
        Tables.colCustomerId: delivery.customerId,
        Tables.colDate: delivery.date,
        Tables.colLiters: delivery.liters,
        Tables.colStatus: delivery.status,
        Tables.colNotes: delivery.notes,
      };

  Future<void> _commitBatchChunks(
    List<Future<void> Function(WriteBatch batch)> ops,
  ) async {
    if (ops.isEmpty) return;
    var batch = _firestore.batch();
    var count = 0;
    for (final op in ops) {
      await op(batch);
      count++;
      if (count >= 400) {
        await batch.commit();
        batch = _firestore.batch();
        count = 0;
      }
    }
    if (count > 0) {
      await batch.commit();
    }
  }

  @override
  Future<List<Customer>> getCustomers({MilkShift? shift}) async {
    final uid = _requireUid();
    Query<Map<String, dynamic>> q =
        _customersCol(uid).orderBy(Tables.colName);
    if (shift != null) {
      q = q.where(Tables.colShift, isEqualTo: shift.toStorage());
    }
    final snap = await _getQueryOfflineAware(q);
    return snap.docs
        .map(
          (d) => Customer.fromMap(
            Map<String, Object?>.from(d.data()),
            idOverride: d.id,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<Customer?> getCustomerById(String id) async {
    final uid = _requireUid();
    final snap = await _getDocOfflineAware(_customersCol(uid).doc(id));
    if (!snap.exists) return null;
    return Customer.fromMap(
      Map<String, Object?>.from(snap.data()!),
      idOverride: snap.id,
    );
  }

  @override
  Future<String> insertCustomer(Customer customer) async {
    final uid = _requireUid();
    final ref = _customersCol(uid).doc();
    await ref.set(_customerPayload(customer));
    return ref.id;
  }

  @override
  Future<void> updateCustomer(Customer customer) async {
    final uid = _requireUid();
    await _customersCol(uid)
        .doc(customer.id)
        .update(_customerPayload(customer));
  }

  @override
  Future<void> deleteCustomer(String id) async {
    final uid = _requireUid();
    final deliveries = await _getQueryOfflineAware(
      _deliveriesCol(uid).where(Tables.colCustomerId, isEqualTo: id),
    );
    final ledger = await _getQueryOfflineAware(_ledgerCol(uid, id));
    final deleteOps = <Future<void> Function(WriteBatch)>[];
    for (final d in deliveries.docs) {
      deleteOps.add((batch) async => batch.delete(d.reference));
    }
    for (final d in ledger.docs) {
      deleteOps.add((batch) async => batch.delete(d.reference));
    }
    await _commitBatchChunks(deleteOps);
    await _customersCol(uid).doc(id).delete();
  }

  @override
  Future<int> getDeliveryCountForCustomer(String customerId) async {
    final uid = _requireUid();
    final snap = await _getQueryOfflineAware(
      _deliveriesCol(uid).where(Tables.colCustomerId, isEqualTo: customerId),
    );
    return snap.docs.length;
  }

  @override
  Future<List<DeliveryWithCustomer>> getDeliveriesForDate(
    String date, {
    required MilkShift shift,
  }) async {
    final uid = _requireUid();
    final customers = await getCustomers();
    final snap = await _getQueryOfflineAware(
      _deliveriesCol(uid).where(Tables.colDate, isEqualTo: date),
    );
    final deliveries = snap.docs
        .map(
          (d) => Delivery.fromMap(
            Map<String, Object?>.from(d.data()),
            idOverride: d.id,
          ),
        )
        .toList(growable: false);
    return mergeDeliveriesForShift(customers, shift, deliveries);
  }

  @override
  Future<void> upsertDelivery(Delivery delivery) async {
    final uid = _requireUid();
    final docId = delivery.id.isNotEmpty
        ? delivery.id
        : DairyRepository.deliveryDocId(delivery.customerId, delivery.date);
    await _deliveriesCol(uid).doc(docId).set(_deliveryPayload(delivery));
  }

  @override
  Future<void> deleteDelivery({
    required String customerId,
    required String date,
  }) async {
    final uid = _requireUid();
    final docId = DairyRepository.deliveryDocId(customerId, date);
    await _deliveriesCol(uid).doc(docId).delete();
  }

  @override
  Future<void> upsertCustomerRate(
    String customerId,
    double ratePerLitre,
  ) async {
    final uid = _requireUid();
    await _customersCol(uid).doc(customerId).update({
      Tables.colRatePerLitre: ratePerLitre,
    });
  }

  @override
  Future<List<MonthTotalRow>> getTotalsForDateRange(
    String startDate,
    String endDate, {
    required MilkShift shift,
  }) async {
    final customers =
        (await getCustomers(shift: shift)).toList(growable: false)
          ..sort((a, b) => a.name.compareTo(b.name));
    if (customers.isEmpty) return const [];

    final uid = _requireUid();
    final snap = await _getQueryOfflineAware(
      _deliveriesCol(uid)
          .where(Tables.colDate, isGreaterThanOrEqualTo: startDate)
          .where(Tables.colDate, isLessThanOrEqualTo: endDate),
    );

    final byCustomer = <String, List<Delivery>>{};
    for (final doc in snap.docs) {
      final d = Delivery.fromMap(
        Map<String, Object?>.from(doc.data()),
        idOverride: doc.id,
      );
      byCustomer.putIfAbsent(d.customerId, () => []).add(d);
    }

    return customers.map((c) {
      final rows = byCustomer[c.id] ?? const [];
      var totalLiters = 0.0;
      var daysPresent = 0;
      var daysAbsent = 0;
      for (final d in rows) {
        if (d.status == Tables.statusPresent) {
          daysPresent++;
          totalLiters += d.liters ?? 0;
        } else if (d.status == Tables.statusAbsent) {
          daysAbsent++;
        }
      }
      return MonthTotalRow(
        customerId: c.id,
        customerName: c.name,
        totalLiters: totalLiters,
        daysPresent: daysPresent,
        daysAbsent: daysAbsent,
      );
    }).toList(growable: false);
  }

  @override
  Future<List<MonthTotalRow>> getMonthTotals(
    int year,
    int month, {
    required MilkShift shift,
  }) async {
    final start = AppDateUtils.firstDayOfMonthStr(year, month);
    final end = AppDateUtils.lastDayOfMonth(year, month);
    return getTotalsForDateRange(start, end, shift: shift);
  }

  @override
  Future<double> getTotalLitersForCustomerInRange(
    String customerId,
    String startDate,
    String endDate,
  ) async {
    try {
      final uid = _requireUid();
      final snap = await _getQueryOfflineAware(
        _deliveriesCol(uid)
            .where(Tables.colCustomerId, isEqualTo: customerId)
            .where(Tables.colDate, isGreaterThanOrEqualTo: startDate)
            .where(Tables.colDate, isLessThanOrEqualTo: endDate)
            .where(Tables.colStatus, isEqualTo: Tables.statusPresent),
      );
      var total = 0.0;
      for (final doc in snap.docs) {
        total += (doc.data()[Tables.colLiters] as num?)?.toDouble() ?? 0;
      }
      return total;
    } on Object {
      return 0;
    }
  }

  @override
  Future<List<Delivery>> getForCustomerAndMonth(
    String customerId,
    int year,
    int month,
  ) async {
    final start = AppDateUtils.firstDayOfMonthStr(year, month);
    final end = AppDateUtils.lastDayOfMonth(year, month);
    return getDeliveriesForCustomerInRange(customerId, start, end);
  }

  @override
  Future<List<Delivery>> getDeliveriesForCustomerInRange(
    String customerId,
    String startDate,
    String endDate,
  ) async {
    try {
      final uid = _requireUid();
      final snap = await _getQueryOfflineAware(
        _deliveriesCol(uid)
            .where(Tables.colCustomerId, isEqualTo: customerId)
            .where(Tables.colDate, isGreaterThanOrEqualTo: startDate)
            .where(Tables.colDate, isLessThanOrEqualTo: endDate)
            .orderBy(Tables.colDate),
      );
      return snap.docs
          .map(
            (d) => Delivery.fromMap(
              Map<String, Object?>.from(d.data()),
              idOverride: d.id,
            ),
          )
          .toList(growable: false);
    } on Object {
      return const [];
    }
  }

  @override
  Future<List<Delivery>> getAllDeliveries() async {
    final uid = _requireUid();
    final snap = await _getQueryOfflineAware(
      _deliveriesCol(uid).orderBy(Tables.colDate),
    );
    return snap.docs
        .map(
          (d) => Delivery.fromMap(
            Map<String, Object?>.from(d.data()),
            idOverride: d.id,
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<({int applied, int skipped})> copyDeliveriesFromDateToDate({
    required String fromDate,
    required String toDate,
    required MilkShift shift,
    bool overwriteExisting = false,
  }) async {
    final source = await getDeliveriesForDate(fromDate, shift: shift);
    var applied = 0;
    var skipped = 0;
    for (final row in source) {
      final d = row.delivery;
      final existingId = DairyRepository.deliveryDocId(d.customerId, toDate);
      if (!overwriteExisting) {
        final uid = _requireUid();
        final existing = await _getDocOfflineAware(
          _deliveriesCol(uid).doc(existingId),
        );
        if (existing.exists) {
          skipped++;
          continue;
        }
      }
      await upsertDelivery(
        Delivery(
          id: existingId,
          customerId: d.customerId,
          date: toDate,
          liters: d.liters,
          status: d.status,
          notes: d.notes,
        ),
      );
      applied++;
    }
    return (applied: applied, skipped: skipped);
  }

  @override
  Future<int> markAllPresentForDate({
    required String date,
    required MilkShift shift,
  }) async {
    final customers = await getCustomers(shift: shift);
    var changed = 0;
    for (final c in customers) {
      final uid = _requireUid();
      final docId = DairyRepository.deliveryDocId(c.id, date);
      final ref = _deliveriesCol(uid).doc(docId);
      final snap = await _getDocOfflineAware(ref);
      if (!snap.exists) {
        await ref.set({
          Tables.colCustomerId: c.id,
          Tables.colDate: date,
          Tables.colLiters: 0.0,
          Tables.colStatus: Tables.statusPresent,
          Tables.colNotes: null,
        });
        changed++;
        continue;
      }
      final status = snap.data()![Tables.colStatus] as String?;
      if (status == Tables.statusAbsent) {
        await ref.update({
          Tables.colStatus: Tables.statusPresent,
          Tables.colLiters: 0.0,
        });
        changed++;
      }
    }
    return changed;
  }

  @override
  Future<void> recordBillSettlement(BillSettlementInput input) async {
    final uid = _requireUid();
    final dup = await _getQueryOfflineAware(
      _ledgerCol(uid, input.customerId)
          .where('period_start', isEqualTo: input.periodStart)
          .where('period_end', isEqualTo: input.periodEnd)
          .limit(1),
    );
    if (dup.docs.isNotEmpty) {
      throw DuplicateBillSettlementException(
        'Settlement already recorded for this period',
      );
    }

    await _firestore.runTransaction((txn) async {
      final custRef = _customersCol(uid).doc(input.customerId);
      final custSnap = await txn.get(custRef);
      if (!custSnap.exists) {
        throw StateError('Customer not found');
      }
      final customer = Customer.fromMap(
        Map<String, Object?>.from(custSnap.data()!),
        idOverride: custSnap.id,
      );
      final ledgerBefore = customer.ledgerBalanceRupees;
      final milk = LedgerMoney.milkSubtotal(
        input.totalLiters,
        input.ratePerLitre,
      );
      final due = LedgerMoney.amountDue(milk, ledgerBefore);
      final ledgerAfter = LedgerMoney.ledgerAfterPayment(
        ledgerBefore: ledgerBefore,
        amountDue: due,
        amountPaid: input.amountPaidRupees,
      );
      final delta =
          LedgerMoney.roundRupees(input.amountPaidRupees - due);
      final entryRef = _ledgerCol(uid, input.customerId).doc();
      txn.set(entryRef, {
        'created_at': DateTime.now().toUtc().toIso8601String(),
        'period_start': input.periodStart,
        'period_end': input.periodEnd,
        'period_kind': input.periodKind,
        'total_liters': input.totalLiters,
        'rate_per_litre': input.ratePerLitre,
        'milk_subtotal_rupees': milk,
        'ledger_before': ledgerBefore,
        'ledger_after': ledgerAfter,
        'amount_due_rupees': due,
        'amount_paid_rupees': input.amountPaidRupees,
        'delta_rupees': delta,
        'note': input.note,
      });
      txn.update(custRef, {Tables.colLedgerBalance: ledgerAfter});
    });
  }

  @override
  Future<void> updateBillSettlementPaid(
    BillSettlementPaidUpdateInput input,
  ) async {
    final uid = _requireUid();
    final allSnap = await _getQueryOfflineAware(
      _ledgerCol(uid, input.customerId).orderBy('period_start'),
    );
    if (allSnap.docs.isEmpty) {
      throw StateError('No settlements found');
    }

    final rows = <({DocumentReference<Map<String, dynamic>> ref, SettlementSnapshot snap})>[];
    for (final doc in allSnap.docs) {
      final data = doc.data();
      rows.add((
        ref: doc.reference,
        snap: SettlementSnapshot(
          periodStart: data['period_start'] as String? ?? '',
          periodEnd: data['period_end'] as String? ?? '',
          totalLiters: (data['total_liters'] as num?)?.toDouble() ?? 0,
          ratePerLitre: (data['rate_per_litre'] as num?)?.toDouble() ?? 0,
          amountPaidRupees:
              (data['amount_paid_rupees'] as num?)?.toDouble() ?? 0,
          ledgerBeforeRupees:
              (data['ledger_before'] as num?)?.toDouble() ?? 0,
          milkSubtotalRupees:
              (data['milk_subtotal_rupees'] as num?)?.toDouble() ?? 0,
          amountDueRupees:
              (data['amount_due_rupees'] as num?)?.toDouble() ?? 0,
          ledgerAfterRupees:
              (data['ledger_after'] as num?)?.toDouble() ?? 0,
          deltaRupees: (data['delta_rupees'] as num?)?.toDouble() ?? 0,
        ),
      ));
    }

    rows.sort((a, b) {
      final s = a.snap.periodStart.compareTo(b.snap.periodStart);
      if (s != 0) return s;
      return a.snap.periodEnd.compareTo(b.snap.periodEnd);
    });

    final chain = rows.map((r) => r.snap).toList(growable: true);
    final editIndex = chain.indexWhere(
      (s) =>
          s.periodStart == input.periodStart &&
          s.periodEnd == input.periodEnd,
    );
    if (editIndex < 0) {
      throw StateError('Settlement not found for period');
    }

    chain[editIndex] = chain[editIndex].withPaid(input.amountPaidRupees);
    final replayed = replaySettlementChain(chain, editIndex: editIndex);
    final finalBalance = replayed.last.ledgerAfterRupees;

    await _firestore.runTransaction((txn) async {
      for (var i = editIndex; i < replayed.length; i++) {
        final snap = replayed[i];
        txn.update(rows[i].ref, {
          if (i == editIndex) 'amount_paid_rupees': snap.amountPaidRupees,
          'ledger_before': snap.ledgerBeforeRupees,
          'milk_subtotal_rupees': snap.milkSubtotalRupees,
          'amount_due_rupees': snap.amountDueRupees,
          'ledger_after': snap.ledgerAfterRupees,
          'delta_rupees': snap.deltaRupees,
        });
      }
      txn.update(_customersCol(uid).doc(input.customerId), {
        Tables.colLedgerBalance: finalBalance,
      });
    });
  }

  @override
  Future<List<LedgerEntry>> getLedgerEntries(
    String customerId, {
    int limit = 50,
  }) async {
    final uid = _requireUid();
    final snap = await _getQueryOfflineAware(
      _ledgerCol(uid, customerId)
          .orderBy('created_at', descending: true)
          .limit(limit),
    );
    return snap.docs
        .map(
          (d) => LedgerEntry.fromFirestore(
            d.id,
            customerId,
            d.data(),
          ),
        )
        .toList(growable: false);
  }

  @override
  Future<LedgerEntry?> getLedgerSettlementForPeriod(
    String customerId,
    String periodStart,
    String periodEnd,
  ) async {
    try {
      final uid = _requireUid();
      final snap = await _getQueryOfflineAware(
        _ledgerCol(uid, customerId)
            .where('period_start', isEqualTo: periodStart)
            .where('period_end', isEqualTo: periodEnd)
            .limit(1),
      );
      if (snap.docs.isEmpty) return null;
      final doc = snap.docs.first;
      return LedgerEntry.fromFirestore(doc.id, customerId, doc.data());
    } on Object {
      return null;
    }
  }
}
