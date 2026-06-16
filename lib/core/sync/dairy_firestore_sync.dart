import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../database/tables.dart';
import '../state/selected_date_notifier.dart';
import '../state/selected_shift_notifier.dart';
import '../utils/date_utils.dart';
import '../../data/models/customer.dart';
import '../../data/models/delivery.dart';
import '../../data/models/milk_shift.dart';

/// Pure merge: same rules as [FirestoreDairyRepository.getDeliveriesForDate].
List<DeliveryWithCustomer> mergeDeliveriesForShift(
  List<Customer> allCustomers,
  MilkShift shift,
  List<Delivery> deliveriesForDate,
) {
  final customers =
      allCustomers.where((c) => c.shift == shift).toList(growable: false)
        ..sort((a, b) => a.name.compareTo(b.name));
  if (customers.isEmpty) return const [];
  final allowedIds = customers.map((c) => c.id).toSet();
  final nameById = {for (final c in customers) c.id: c.name};
  final out = <DeliveryWithCustomer>[];
  for (final d in deliveriesForDate) {
    if (!allowedIds.contains(d.customerId)) continue;
    out.add(DeliveryWithCustomer(
      delivery: d,
      customerName: nameById[d.customerId] ?? '',
    ));
  }
  out.sort((a, b) => a.customerName.compareTo(b.customerName));
  return out;
}

/// In-memory mirror of Firestore customers + deliveries for the selected date,
/// updated via snapshot listeners for fast UI and multi-device sync.
///
/// When [disabled] (tests or non-Firestore repo), [start] / [stop] are no-ops.
class DairyFirestoreSync extends ChangeNotifier {
  DairyFirestoreSync({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
    required SelectedDateNotifier dateNotifier,
    required SelectedShiftNotifier shiftNotifier,
  })  : _firestore = firestore,
        _auth = auth,
        _dateNotifier = dateNotifier,
        _shiftNotifier = shiftNotifier,
        _disabled = false;

  DairyFirestoreSync.disabled()
      : _firestore = null,
        _auth = null,
        _dateNotifier = null,
        _shiftNotifier = null,
        _disabled = true;

  final FirebaseFirestore? _firestore;
  final FirebaseAuth? _auth;
  final SelectedDateNotifier? _dateNotifier;
  final SelectedShiftNotifier? _shiftNotifier;

  final bool _disabled;

  bool get isDisabled => _disabled;

  List<Customer> _allCustomers = [];
  List<Delivery> _deliveriesForSubscribedDate = [];
  String? _subscribedDateKey;
  bool _customersHydrated = false;
  bool _deliveriesHydrated = false;
  String? _errorMessage;
  bool _started = false;

  String? _uid;

  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _customerSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _deliverySub;

  /// True after first snapshot for customers and for the active date's deliveries.
  bool get isHydrated => _customersHydrated && _deliveriesHydrated;

  String? get errorMessage => _errorMessage;

  /// All customers, sorted by name (same as `getCustomers()` without shift).
  List<Customer> get allCustomers => List.unmodifiable(_allCustomers);

  List<Customer> customersForShift(MilkShift shift) {
    final list =
        _allCustomers.where((c) => c.shift == shift).toList(growable: false);
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  /// Same merge rules as [FirestoreDairyRepository.getDeliveriesForDate].
  List<DeliveryWithCustomer> homeDeliveries(MilkShift shift) =>
      mergeDeliveriesForShift(_allCustomers, shift, _deliveriesForSubscribedDate);

  bool get anyCustomerInDb => _allCustomers.isNotEmpty;

  CollectionReference<Map<String, dynamic>>? get _customersCol {
    final u = _uid;
    final fs = _firestore;
    if (u == null || fs == null) return null;
    return fs.collection('users').doc(u).collection('customers');
  }

  CollectionReference<Map<String, dynamic>>? get _deliveriesCol {
    final u = _uid;
    final fs = _firestore;
    if (u == null || fs == null) return null;
    return fs.collection('users').doc(u).collection('deliveries');
  }

  void start() {
    if (_disabled || _started) return;
    _started = true;
    final auth = _auth!;
    _authSub = auth.authStateChanges().listen(_onAuthChanged);
    _dateNotifier!.addListener(_onDateOrShiftChanged);
    _shiftNotifier!.addListener(_onDateOrShiftChanged);
    _onAuthChanged(auth.currentUser);
  }

  void stop() {
    if (_disabled) return;
    _started = false;
    _authSub?.cancel();
    _authSub = null;
    _dateNotifier?.removeListener(_onDateOrShiftChanged);
    _shiftNotifier?.removeListener(_onDateOrShiftChanged);
    _cancelFirestoreSubs();
    _resetLocalState();
    notifyListeners();
  }

  /// Force a server read for customers + current date deliveries (pull-to-refresh).
  Future<void> refreshFromServer() async {
    if (_disabled || _uid == null) return;
    final customersCol = _customersCol;
    final deliveriesCol = _deliveriesCol;
    final dateNotifier = _dateNotifier;
    if (customersCol == null || deliveriesCol == null || dateNotifier == null) {
      return;
    }
    final dateStr = AppDateUtils.toStorageDate(dateNotifier.selectedDate);
    try {
      _errorMessage = null;
      final results = await Future.wait<QuerySnapshot<Map<String, dynamic>>>([
        customersCol.orderBy(Tables.colName).get(
              const GetOptions(source: Source.server),
            ),
        deliveriesCol
            .where(Tables.colDate, isEqualTo: dateStr)
            .get(const GetOptions(source: Source.server)),
      ]);
      _applyCustomerSnapshot(results[0]);
      _applyDeliverySnapshot(results[1]);
      notifyListeners();
    } catch (e, st) {
      if (kDebugMode) {
        debugPrint('DairyFirestoreSync.refreshFromServer: $e');
        debugPrintStack(stackTrace: st);
      }
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void _onAuthChanged(User? user) {
    if (_disabled) return;
    _cancelFirestoreSubs();
    if (user == null) {
      _uid = null;
      _resetLocalState();
      notifyListeners();
      return;
    }
    _uid = user.uid;
    _subscribedDateKey = null;
    _customersHydrated = false;
    _deliveriesHydrated = false;
    _errorMessage = null;
    _attachCustomerListener();
    _attachDeliveryListener();
  }

  void _onDateOrShiftChanged() {
    if (_disabled || _uid == null) return;
    _attachDeliveryListener();
  }

  void _cancelFirestoreSubs() {
    _customerSub?.cancel();
    _customerSub = null;
    _deliverySub?.cancel();
    _deliverySub = null;
  }

  void _resetLocalState() {
    _allCustomers = [];
    _deliveriesForSubscribedDate = [];
    _subscribedDateKey = null;
    _customersHydrated = false;
    _deliveriesHydrated = false;
    _errorMessage = null;
  }

  void _attachCustomerListener() {
    if (_disabled) return;
    final col = _customersCol;
    if (col == null) return;
    _customerSub?.cancel();
    _customerSub = col.orderBy(Tables.colName).snapshots().listen(
      (snap) {
        _applyCustomerSnapshot(snap);
        notifyListeners();
      },
      onError: (Object e, StackTrace st) {
        if (kDebugMode) {
          debugPrint('DairyFirestoreSync customers listener: $e');
          debugPrintStack(stackTrace: st);
        }
        _errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  void _applyCustomerSnapshot(QuerySnapshot<Map<String, dynamic>> snap) {
    _allCustomers = snap.docs
        .map(
          (d) => Customer.fromMap(
            Map<String, Object?>.from(d.data()),
            idOverride: d.id,
          ),
        )
        .toList(growable: false);
    _customersHydrated = true;
    _errorMessage = null;
  }

  void _attachDeliveryListener() {
    if (_disabled) return;
    final col = _deliveriesCol;
    final dateNotifier = _dateNotifier;
    if (col == null || dateNotifier == null) return;

    final dateStr = AppDateUtils.toStorageDate(dateNotifier.selectedDate);
    if (_subscribedDateKey == dateStr && _deliverySub != null) {
      return;
    }
    _subscribedDateKey = dateStr;
    _deliveriesHydrated = false;
    _deliverySub?.cancel();
    _deliverySub = col
        .where(Tables.colDate, isEqualTo: dateStr)
        .snapshots()
        .listen(
      (snap) {
        _applyDeliverySnapshot(snap);
        notifyListeners();
      },
      onError: (Object e, StackTrace st) {
        if (kDebugMode) {
          debugPrint('DairyFirestoreSync deliveries listener: $e');
          debugPrintStack(stackTrace: st);
        }
        _errorMessage = e.toString();
        notifyListeners();
      },
    );
  }

  void _applyDeliverySnapshot(QuerySnapshot<Map<String, dynamic>> snap) {
    _deliveriesForSubscribedDate = snap.docs
        .map(
          (d) => Delivery.fromMap(
            Map<String, Object?>.from(d.data()),
            idOverride: d.id,
          ),
        )
        .toList(growable: false);
    _deliveriesHydrated = true;
    _errorMessage = null;
  }

  @override
  void dispose() {
    stop();
    super.dispose();
  }
}
