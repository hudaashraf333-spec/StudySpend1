import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Opens and creates the local SQLite database for SmartSpend.
class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const String _fileName = 'smartspend.db';
  static const int _version = 1;
  static const String transactionsTable = 'transactions';
  static const String preferencesTable = 'app_preferences';

  Database? _database;

  Future<Database> get database async {
    return _database ??= await _open();
  }

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), _fileName);
    return openDatabase(
      path,
      version: _version,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $transactionsTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount_cents INTEGER NOT NULL CHECK (amount_cents > 0),
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        date TEXT NOT NULL,
        description TEXT NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_transactions_date ON $transactionsTable(date)',
    );
    await db.execute(
      'CREATE INDEX idx_transactions_type ON $transactionsTable(type)',
    );

    await db.execute('''
      CREATE TABLE $preferencesTable (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    final db = _database;
    _database = null;
    await db?.close();
  }
}
