import 'dart:async';

import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import 'tables.dart';

class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _db;
  static const int _version = 4;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  /// Absolute path to the SQLite file (read-only sharing / backup).
  static Future<String> get databaseFilePath async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    return join(documentsDirectory.path, 'dairy.db');
  }

  Future<Database> _init() async {
    final path = await databaseFilePath;

    return openDatabase(
      path,
      version: _version,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
      onOpen: _onOpen,
    );
  }

  /// Column names for [table] (lowercased for comparison).
  static Future<Set<String>> _columnNames(Database db, String table) async {
    final rows = await db.rawQuery('PRAGMA table_info($table)');
    return rows
        .map((r) => (r['name'] as String?)?.toLowerCase())
        .whereType<String>()
        .toSet();
  }

  /// Ensures migrated columns exist (idempotent). Handles failed upgrades where
  /// `ALTER TABLE ... NOT NULL` is rejected by older Android SQLite.
  Future<void> _ensureCustomerColumns(Database db) async {
    final cols = await _columnNames(db, Tables.customers);
    if (!cols.contains(Tables.colAddress.toLowerCase())) {
      await db.execute(
        'ALTER TABLE ${Tables.customers} ADD COLUMN ${Tables.colAddress} TEXT',
      );
    }
    if (!cols.contains(Tables.colShift.toLowerCase())) {
      await db.execute(
        "ALTER TABLE ${Tables.customers} ADD COLUMN ${Tables.colShift} TEXT DEFAULT 'morning'",
      );
    }
    if (!cols.contains(Tables.colMilkType.toLowerCase())) {
      await db.execute(
        "ALTER TABLE ${Tables.customers} ADD COLUMN ${Tables.colMilkType} TEXT DEFAULT 'cow'",
      );
    }
  }

  Future<void> _onOpen(Database db) async {
    await _ensureCustomerColumns(db);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${Tables.customers} (
        ${Tables.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${Tables.colName} TEXT NOT NULL,
        ${Tables.colPhone} TEXT,
        ${Tables.colAddress} TEXT,
        ${Tables.colCreatedAt} TEXT NOT NULL,
        ${Tables.colShift} TEXT NOT NULL DEFAULT 'morning',
        ${Tables.colMilkType} TEXT NOT NULL DEFAULT 'cow'
      )
    ''');

    await db.execute('''
      CREATE TABLE ${Tables.deliveries} (
        ${Tables.colId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${Tables.colCustomerId} INTEGER NOT NULL,
        ${Tables.colDate} TEXT NOT NULL,
        ${Tables.colLiters} REAL,
        ${Tables.colStatus} TEXT NOT NULL,
        ${Tables.colNotes} TEXT,
        FOREIGN KEY (${Tables.colCustomerId}) REFERENCES ${Tables.customers}(${Tables.colId}),
        UNIQUE(${Tables.colCustomerId}, ${Tables.colDate})
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_deliveries_date ON ${Tables.deliveries}(${Tables.colDate});',
    );
    await db.execute(
      'CREATE INDEX idx_deliveries_customer_date ON ${Tables.deliveries}(${Tables.colCustomerId}, ${Tables.colDate});',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      final cols = await _columnNames(db, Tables.customers);
      if (!cols.contains(Tables.colAddress.toLowerCase())) {
        await db.execute(
          'ALTER TABLE ${Tables.customers} ADD COLUMN ${Tables.colAddress} TEXT',
        );
      }
    }
    if (oldVersion < 3) {
      final cols = await _columnNames(db, Tables.customers);
      if (!cols.contains(Tables.colShift.toLowerCase())) {
        await db.execute(
          "ALTER TABLE ${Tables.customers} ADD COLUMN ${Tables.colShift} TEXT DEFAULT 'morning'",
        );
      }
    }
    if (oldVersion < 4) {
      final cols = await _columnNames(db, Tables.customers);
      if (!cols.contains(Tables.colMilkType.toLowerCase())) {
        await db.execute(
          "ALTER TABLE ${Tables.customers} ADD COLUMN ${Tables.colMilkType} TEXT DEFAULT 'cow'",
        );
      }
    }
    await _ensureCustomerColumns(db);
  }

  Future<void> close() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
  }
}
