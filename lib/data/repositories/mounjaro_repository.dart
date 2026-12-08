import 'package:mounjaro/data/database/app_database.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/side_effect_log.dart';
import 'package:mounjaro/data/models/supplement_reminder.dart';
import 'package:mounjaro/data/models/user_profile.dart';
import 'package:mounjaro/data/models/weight_log.dart';
import 'package:sqflite/sqflite.dart';

class MounjaroRepository {
  MounjaroRepository({Database? testDatabase}) : _testDatabase = testDatabase;

  static final MounjaroRepository instance = MounjaroRepository();

  final Database? _testDatabase;

  Future<Database> get _db async {
    if (_testDatabase != null) return _testDatabase;
    return AppDatabase.instance.database;
  }

  // ---------------------------------------------------------------------------
  // USER PROFILE
  // ---------------------------------------------------------------------------

  Future<UserProfile?> getUserProfile() async {
    final db = await _db;
    final rows = await db.query('user_profile', where: 'id = 1', limit: 1);
    if (rows.isEmpty) return null;
    return UserProfile.fromMap(rows.first);
  }

  Future<UserProfile> saveUserProfile(UserProfile profile) async {
    final db = await _db;
    final updated = profile.copyWith(id: 1, updatedAt: DateTime.now());
    await db.insert(
      'user_profile',
      updated.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return updated;
  }

  // ---------------------------------------------------------------------------
  // INJECTION LOGS
  // ---------------------------------------------------------------------------

  Future<List<InjectionLog>> getInjections({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async {
    return _queryByRange(
      table: 'injection_logs',
      from: from,
      to: to,
      descending: descending,
      mapper: InjectionLog.fromMap,
    );
  }

  Future<InjectionLog> insertInjection(InjectionLog log) async {
    final db = await _db;
    final id = await db.insert('injection_logs', log.toMap());
    return log.copyWith(id: id);
  }

  Future<int> updateInjection(InjectionLog log) async {
    if (log.id == null) {
      throw ArgumentError('Güncellenecek enjeksiyon kaydının id değeri yok.');
    }
    final db = await _db;
    return db.update(
      'injection_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  Future<int> deleteInjection(int id) async {
    final db = await _db;
    return db.delete('injection_logs', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // WEIGHT LOGS
  // ---------------------------------------------------------------------------

  Future<List<WeightLog>> getWeights({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async {
    return _queryByRange(
      table: 'weight_logs',
      from: from,
      to: to,
      descending: descending,
      mapper: WeightLog.fromMap,
    );
  }

  Future<WeightLog> insertWeight(WeightLog log) async {
    final db = await _db;
    final id = await db.insert('weight_logs', log.toMap());
    return log.copyWith(id: id);
  }

  Future<int> updateWeight(WeightLog log) async {
    if (log.id == null) {
      throw ArgumentError('Güncellenecek kilo kaydının id değeri yok.');
    }
    final db = await _db;
    return db.update(
      'weight_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  Future<int> deleteWeight(int id) async {
    final db = await _db;
    return db.delete('weight_logs', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // BODY MEASUREMENT LOGS (BEL & BASEN)
  // ---------------------------------------------------------------------------

  Future<List<BodyMeasurementLog>> getMeasurements({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async {
    return _queryByRange(
      table: 'body_measurement_logs',
      from: from,
      to: to,
      descending: descending,
      mapper: BodyMeasurementLog.fromMap,
    );
  }

  Future<BodyMeasurementLog> insertMeasurement(BodyMeasurementLog log) async {
    final db = await _db;
    final id = await db.insert('body_measurement_logs', log.toMap());
    return log.copyWith(id: id);
  }

  Future<int> updateMeasurement(BodyMeasurementLog log) async {
    if (log.id == null) {
      throw ArgumentError('Güncellenecek ölçü kaydının id değeri yok.');
    }
    final db = await _db;
    return db.update(
      'body_measurement_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  Future<int> deleteMeasurement(int id) async {
    final db = await _db;
    return db.delete('body_measurement_logs', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // SIDE EFFECT LOGS
  // ---------------------------------------------------------------------------

  Future<List<SideEffectLog>> getSideEffects({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async {
    return _queryByRange(
      table: 'side_effect_logs',
      from: from,
      to: to,
      descending: descending,
      mapper: SideEffectLog.fromMap,
    );
  }

  Future<SideEffectLog> insertSideEffect(SideEffectLog log) async {
    final db = await _db;
    final id = await db.insert('side_effect_logs', log.toMap());
    return log.copyWith(id: id);
  }

  Future<int> updateSideEffect(SideEffectLog log) async {
    if (log.id == null) {
      throw ArgumentError('Güncellenecek yan etki kaydının id değeri yok.');
    }
    final db = await _db;
    return db.update(
      'side_effect_logs',
      log.toMap(),
      where: 'id = ?',
      whereArgs: [log.id],
    );
  }

  Future<int> deleteSideEffect(int id) async {
    final db = await _db;
    return db.delete('side_effect_logs', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // SUPPLEMENT REMINDERS (TAKVİYELER)
  // ---------------------------------------------------------------------------

  Future<List<SupplementReminder>> getSupplements() async {
    final db = await _db;
    final rows = await db.query(
      'supplement_reminders',
      orderBy: 'created_at ASC',
    );
    return rows.map(SupplementReminder.fromMap).toList();
  }

  Future<SupplementReminder> insertSupplement(SupplementReminder item) async {
    final db = await _db;
    final id = await db.insert('supplement_reminders', item.toMap());
    return item.copyWith(id: id);
  }

  Future<int> updateSupplement(SupplementReminder item) async {
    if (item.id == null) {
      throw ArgumentError('Güncellenecek takviye kaydının id değeri yok.');
    }
    final db = await _db;
    return db.update(
      'supplement_reminders',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> deleteSupplement(int id) async {
    final db = await _db;
    return db.delete('supplement_reminders', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------------------------------------------------------------------
  // BACKUP & RESTORE (LOKAL JSON)
  // ---------------------------------------------------------------------------

  Future<Map<String, dynamic>> exportAllToJson() async {
    final profile = await getUserProfile();
    final injections = await getInjections(descending: false);
    final weights = await getWeights(descending: false);
    final measurements = await getMeasurements(descending: false);
    final sideEffects = await getSideEffects(descending: false);
    final supplements = await getSupplements();

    return {
      'schemaVersion': AppDatabase.databaseVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': profile?.toJson(),
      'injections': injections.map((e) => e.toJson()).toList(),
      'weights': weights.map((e) => e.toJson()).toList(),
      'measurements': measurements.map((e) => e.toJson()).toList(),
      'sideEffects': sideEffects.map((e) => e.toJson()).toList(),
      'supplements': supplements.map((e) => e.toJson()).toList(),
    };
  }

  Future<void> importAllFromJson(
    Map<String, dynamic> data, {
    bool replaceExisting = true,
  }) async {
    final db = await _db;
    await db.transaction((txn) async {
      if (replaceExisting) {
        await txn.delete('user_profile');
        await txn.delete('injection_logs');
        await txn.delete('weight_logs');
        await txn.delete('body_measurement_logs');
        await txn.delete('side_effect_logs');
        await txn.delete('supplement_reminders');
      }

      if (data['profile'] is Map<String, dynamic>) {
        final profile =
            UserProfile.fromJson(data['profile'] as Map<String, dynamic>);
        await txn.insert(
          'user_profile',
          profile.copyWith(id: 1).toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      final injections = (data['injections'] as List<dynamic>? ?? [])
          .map((e) => InjectionLog.fromJson(e as Map<String, dynamic>));
      for (final item in injections) {
        await txn.insert('injection_logs', item.copyWith(id: null).toMap());
      }

      final weights = (data['weights'] as List<dynamic>? ?? [])
          .map((e) => WeightLog.fromJson(e as Map<String, dynamic>));
      for (final item in weights) {
        await txn.insert('weight_logs', item.copyWith(id: null).toMap());
      }

      final measurements = (data['measurements'] as List<dynamic>? ?? [])
          .map((e) => BodyMeasurementLog.fromJson(e as Map<String, dynamic>));
      for (final item in measurements) {
        await txn.insert(
          'body_measurement_logs',
          item.copyWith(id: null).toMap(),
        );
      }

      final sideEffects = (data['sideEffects'] as List<dynamic>? ?? [])
          .map((e) => SideEffectLog.fromJson(e as Map<String, dynamic>));
      for (final item in sideEffects) {
        await txn.insert('side_effect_logs', item.copyWith(id: null).toMap());
      }

      final supplements = (data['supplements'] as List<dynamic>? ?? [])
          .map((e) => SupplementReminder.fromJson(e as Map<String, dynamic>));
      for (final item in supplements) {
        await txn.insert(
          'supplement_reminders',
          item.copyWith(id: null).toMap(),
        );
      }
    });
  }

  Future<void> clearAllData() async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete('user_profile');
      await txn.delete('injection_logs');
      await txn.delete('weight_logs');
      await txn.delete('body_measurement_logs');
      await txn.delete('side_effect_logs');
      await txn.delete('supplement_reminders');
    });
  }

  Future<List<T>> _queryByRange<T>({
    required String table,
    required T Function(Map<String, Object?>) mapper,
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async {
    final db = await _db;
    final whereClauses = <String>[];
    final whereArgs = <Object?>[];

    if (from != null) {
      whereClauses.add('timestamp >= ?');
      whereArgs.add(from.millisecondsSinceEpoch);
    }
    if (to != null) {
      whereClauses.add('timestamp <= ?');
      whereArgs.add(to.millisecondsSinceEpoch);
    }

    final rows = await db.query(
      table,
      where: whereClauses.isEmpty ? null : whereClauses.join(' AND '),
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: 'timestamp ${descending ? 'DESC' : 'ASC'}',
    );
    return rows.map(mapper).toList();
  }
}
