import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../database/database_helper.dart';
import '../database/tables.dart';
import '../../data/models/delivery.dart';
import '../../data/repository/dairy_repository.dart';

/// One-time upload of legacy Sqflite data after sign-in (skips if cloud already has data).
class SqliteToFirestoreMigration {
  SqliteToFirestoreMigration._();

  static String _prefsKey(String uid) =>
      'dairy_sqlite_migrated_to_firestore_v1_$uid';

  static Future<void> runIfNeeded({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) async {
    if (Firebase.apps.isEmpty) return;

    final fs = firestore ?? FirebaseFirestore.instance;
    final fa = auth ?? FirebaseAuth.instance;
    final user = fa.currentUser;
    if (user == null) return;

    final prefs = await SharedPreferences.getInstance();
    final key = _prefsKey(user.uid);
    if (prefs.getBool(key) == true) return;

    final userRef = fs.collection('users').doc(user.uid);
    final remotePeek = await userRef.collection('customers').limit(1).get();
    if (remotePeek.docs.isNotEmpty) {
      await prefs.setBool(key, true);
      return;
    }

    final db = await DatabaseHelper.instance.database;
    final localCustomers =
        await db.query(Tables.customers, orderBy: Tables.colId);
    final localDeliveries =
        await db.query(Tables.deliveries, orderBy: Tables.colId);

    if (localCustomers.isEmpty && localDeliveries.isEmpty) {
      await prefs.setBool(key, true);
      return;
    }

    final idMap = <int, String>{};
    var batch = fs.batch();
    var ops = 0;

    Future<void> commitIfNeeded() async {
      if (ops >= 400) {
        await batch.commit();
        batch = fs.batch();
        ops = 0;
      }
    }

    for (final row in localCustomers) {
      final oldId = row[Tables.colId] as int;
      final docRef = userRef.collection('customers').doc();
      idMap[oldId] = docRef.id;
      batch.set(docRef, {
        Tables.colName: row[Tables.colName],
        Tables.colPhone: row[Tables.colPhone],
        Tables.colAddress: row[Tables.colAddress],
        Tables.colCreatedAt: row[Tables.colCreatedAt],
        Tables.colShift: row[Tables.colShift],
        Tables.colMilkType: row[Tables.colMilkType],
      });
      ops++;
      await commitIfNeeded();
    }

    for (final row in localDeliveries) {
      final oldCid = row[Tables.colCustomerId] as int;
      final newCid = idMap[oldCid];
      if (newCid == null) continue;
      final date = row[Tables.colDate] as String;
      final delId = DairyRepository.deliveryDocId(newCid, date);
      final d = Delivery(
        id: delId,
        customerId: newCid,
        date: date,
        liters: (row[Tables.colLiters] as num?)?.toDouble(),
        status: row[Tables.colStatus] as String,
        notes: row[Tables.colNotes] as String?,
      );
      batch.set(
        userRef.collection('deliveries').doc(delId),
        {
          Tables.colCustomerId: d.customerId,
          Tables.colDate: d.date,
          Tables.colLiters: d.liters,
          Tables.colStatus: d.status,
          Tables.colNotes: d.notes,
        },
      );
      ops++;
      await commitIfNeeded();
    }

    if (ops > 0) {
      await batch.commit();
    }
    await prefs.setBool(key, true);
  }
}
