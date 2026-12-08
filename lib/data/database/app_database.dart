import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();

  static final AppDatabase instance = AppDatabase._();

  static const String databaseName = 'mounjaro_tracker.db';
  static const int databaseVersion = 4;

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _open();
    return _database!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, databaseName);
    return openDatabase(
      path,
      version: databaseVersion,
      onCreate: createSchema,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onUpgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    final columns = await db.rawQuery('PRAGMA table_info(user_profile)');
    final columnNames =
        columns.map((row) => row['name']?.toString()).whereType<String>().toSet();

    if (oldVersion < 2 && !columnNames.contains('remaining_doses')) {
      await db.execute(
        'ALTER TABLE user_profile ADD COLUMN remaining_doses INTEGER',
      );
    }
    if (oldVersion < 3 && !columnNames.contains('remaining_mg')) {
      await db.execute(
        'ALTER TABLE user_profile ADD COLUMN remaining_mg REAL',
      );
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS supplement_reminders (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          frequency TEXT NOT NULL,
          hour INTEGER NOT NULL,
          minute INTEGER NOT NULL,
          enabled INTEGER NOT NULL DEFAULT 1,
          note TEXT,
          created_at INTEGER NOT NULL
        )
      ''');
    }
  }

  /// Veritabanı tablolarını ve geçmiş tarihli sorgular için indeksleri oluşturur.
  static Future<void> createSchema(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY,
        starting_weight_kg REAL NOT NULL,
        target_weight_kg REAL NOT NULL,
        height_cm REAL,
        current_dose_mg REAL NOT NULL DEFAULT 2.5,
        preferred_injection_weekday INTEGER NOT NULL DEFAULT 7,
        preferred_injection_hour INTEGER NOT NULL DEFAULT 20,
        preferred_injection_minute INTEGER NOT NULL DEFAULT 0,
        injection_interval_days INTEGER NOT NULL DEFAULT 7,
        reminder_enabled INTEGER NOT NULL DEFAULT 1,
        reminder_day_before_enabled INTEGER NOT NULL DEFAULT 1,
        remaining_mg REAL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE injection_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp INTEGER NOT NULL,
        dose_mg REAL NOT NULL,
        site TEXT NOT NULL,
        note TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_injection_logs_ts ON injection_logs (timestamp DESC)',
    );

    await db.execute('''
      CREATE TABLE weight_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp INTEGER NOT NULL,
        weight_kg REAL NOT NULL,
        note TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_weight_logs_ts ON weight_logs (timestamp DESC)',
    );

    await db.execute('''
      CREATE TABLE body_measurement_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp INTEGER NOT NULL,
        waist_cm REAL,
        hip_cm REAL,
        note TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_body_measurement_logs_ts ON body_measurement_logs (timestamp DESC)',
    );

    await db.execute('''
      CREATE TABLE side_effect_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        timestamp INTEGER NOT NULL,
        symptoms_json TEXT NOT NULL,
        severity INTEGER NOT NULL,
        dose_mg REAL,
        note TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
    await db.execute(
      'CREATE INDEX idx_side_effect_logs_ts ON side_effect_logs (timestamp DESC)',
    );

    await db.execute('''
      CREATE TABLE supplement_reminders (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        frequency TEXT NOT NULL,
        hour INTEGER NOT NULL,
        minute INTEGER NOT NULL,
        enabled INTEGER NOT NULL DEFAULT 1,
        note TEXT,
        created_at INTEGER NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
