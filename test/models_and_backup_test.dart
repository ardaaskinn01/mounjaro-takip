import 'package:flutter_test/flutter_test.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/side_effect_log.dart';
import 'package:mounjaro/data/models/supplement_reminder.dart';
import 'package:mounjaro/data/models/user_profile.dart';
import 'package:mounjaro/data/models/weight_log.dart';
import 'package:mounjaro/data/repositories/mounjaro_repository.dart';

class _InMemoryRepository extends MounjaroRepository {
  UserProfile? _profile;
  final List<InjectionLog> _injections = [];
  final List<WeightLog> _weights = [];
  final List<BodyMeasurementLog> _measurements = [];
  final List<SideEffectLog> _sideEffects = [];
  int _nextId = 1;

  @override
  Future<UserProfile?> getUserProfile() async => _profile;

  @override
  Future<UserProfile> saveUserProfile(UserProfile profile) async {
    _profile = profile;
    return profile;
  }

  @override
  Future<List<InjectionLog>> getInjections({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async {
    final list = [..._injections];
    list.sort((a, b) => descending
        ? b.timestamp.compareTo(a.timestamp)
        : a.timestamp.compareTo(b.timestamp));
    return list;
  }

  @override
  Future<InjectionLog> insertInjection(InjectionLog log) async {
    final saved = log.copyWith(id: _nextId++);
    _injections.add(saved);
    return saved;
  }

  @override
  Future<int> updateInjection(InjectionLog log) async {
    final idx = _injections.indexWhere((e) => e.id == log.id);
    if (idx == -1) return 0;
    _injections[idx] = log;
    return 1;
  }

  @override
  Future<int> deleteInjection(int id) async {
    _injections.removeWhere((e) => e.id == id);
    return 1;
  }

  @override
  Future<List<WeightLog>> getWeights({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async {
    final list = [..._weights];
    list.sort((a, b) => descending
        ? b.timestamp.compareTo(a.timestamp)
        : a.timestamp.compareTo(b.timestamp));
    return list;
  }

  @override
  Future<WeightLog> insertWeight(WeightLog log) async {
    final saved = log.copyWith(id: _nextId++);
    _weights.add(saved);
    return saved;
  }

  @override
  Future<int> updateWeight(WeightLog log) async {
    final idx = _weights.indexWhere((e) => e.id == log.id);
    if (idx == -1) return 0;
    _weights[idx] = log;
    return 1;
  }

  @override
  Future<int> deleteWeight(int id) async {
    _weights.removeWhere((e) => e.id == id);
    return 1;
  }

  @override
  Future<List<BodyMeasurementLog>> getMeasurements({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async {
    final list = [..._measurements];
    list.sort((a, b) => descending
        ? b.timestamp.compareTo(a.timestamp)
        : a.timestamp.compareTo(b.timestamp));
    return list;
  }

  @override
  Future<BodyMeasurementLog> insertMeasurement(BodyMeasurementLog log) async {
    final saved = log.copyWith(id: _nextId++);
    _measurements.add(saved);
    return saved;
  }

  @override
  Future<int> updateMeasurement(BodyMeasurementLog log) async {
    final idx = _measurements.indexWhere((e) => e.id == log.id);
    if (idx == -1) return 0;
    _measurements[idx] = log;
    return 1;
  }

  @override
  Future<int> deleteMeasurement(int id) async {
    _measurements.removeWhere((e) => e.id == id);
    return 1;
  }

  @override
  Future<List<SideEffectLog>> getSideEffects({
    DateTime? from,
    DateTime? to,
    bool descending = true,
  }) async {
    final list = [..._sideEffects];
    list.sort((a, b) => descending
        ? b.timestamp.compareTo(a.timestamp)
        : a.timestamp.compareTo(b.timestamp));
    return list;
  }

  @override
  Future<SideEffectLog> insertSideEffect(SideEffectLog log) async {
    final saved = log.copyWith(id: _nextId++);
    _sideEffects.add(saved);
    return saved;
  }

  @override
  Future<int> updateSideEffect(SideEffectLog log) async {
    final idx = _sideEffects.indexWhere((e) => e.id == log.id);
    if (idx == -1) return 0;
    _sideEffects[idx] = log;
    return 1;
  }

  @override
  Future<int> deleteSideEffect(int id) async {
    _sideEffects.removeWhere((e) => e.id == id);
    return 1;
  }

  @override
  Future<List<SupplementReminder>> getSupplements() async => [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Tüm modeller Map ve JSON dönüşümlerini kayıpsız korur', () {
    final now = DateTime(2026, 4, 10, 20, 30);

    final profile = UserProfile(
      startingWeightKg: 98.5,
      targetWeightKg: 70.0,
      heightCm: 168,
      currentDoseMg: 7.5,
      preferredInjectionWeekday: DateTime.sunday,
      preferredInjectionHour: 20,
      preferredInjectionMinute: 15,
      reminderEnabled: true,
      reminderDayBeforeEnabled: true,
      createdAt: now,
      updatedAt: now,
    );
    expect(UserProfile.fromMap(profile.toMap()).targetWeightKg, 70.0);
    expect(UserProfile.fromJson(profile.toJson()).currentDoseMg, 7.5);

    final inj = InjectionLog(
      id: 3,
      timestamp: now,
      doseMg: 7.5,
      site: InjectionSite.leftThigh,
      note: '8 ay önceki not',
      createdAt: now,
    );
    expect(InjectionLog.fromMap(inj.toMap()).site, InjectionSite.leftThigh);
    expect(InjectionLog.fromJson(inj.toJson()).doseMg, 7.5);

    final weight = WeightLog(
      id: 4,
      timestamp: now,
      weightKg: 89.2,
      note: 'Sabah',
      createdAt: now,
    );
    expect(WeightLog.fromMap(weight.toMap()).weightKg, 89.2);
    expect(WeightLog.fromJson(weight.toJson()).note, 'Sabah');

    final meas = BodyMeasurementLog(
      id: 5,
      timestamp: now,
      waistCm: 91.5,
      hipCm: 106.0,
      createdAt: now,
    );
    expect(BodyMeasurementLog.fromMap(meas.toMap()).waistCm, 91.5);
    expect(BodyMeasurementLog.fromJson(meas.toJson()).hipCm, 106.0);

    final se = SideEffectLog(
      id: 6,
      timestamp: now,
      symptoms: const ['Mide bulantısı', 'Yorgunluk'],
      severity: 3,
      doseMg: 7.5,
      createdAt: now,
    );
    expect(SideEffectLog.fromMap(se.toMap()).symptoms.length, 2);
    expect(SideEffectLog.fromJson(se.toJson()).severity, 3);
  });

  test('Virgül ve nokta ondalık ayracı doğru ayrıştırılır', () {
    expect(parseDecimalTr('82,5'), 82.5);
    expect(parseDecimalTr('82.5'), 82.5);
    expect(parseDecimalTr('  70,25 '), 70.25);
    expect(parseDecimalTr(''), isNull);
    expect(parseDecimalTr('abc'), isNull);
  });

  test('8 ay geçmişe dönük CRUD ve kronolojik sıralama doğru çalışır', () async {
    final repo = _InMemoryRepository();
    final controller = AppDataController(repository: repo);
    final now = DateTime(2026, 12, 6, 18, 0);

    await repo.saveUserProfile(
      UserProfile(
        startingWeightKg: 100,
        targetWeightKg: 75,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await controller.loadAll();

    // 8 ay önce (Nisan) ve bugün kayıt ekle
    final eightMonthsAgo = DateTime(2026, 4, 5, 20, 0);
    final fourMonthsAgo = DateTime(2026, 8, 5, 20, 0);
    final oldInj = await controller.addInjection(
      InjectionLog(
        timestamp: eightMonthsAgo,
        doseMg: 2.5,
        site: InjectionSite.rightAbdomen,
        createdAt: now,
      ),
    );
    await controller.addInjection(
      InjectionLog(
        timestamp: fourMonthsAgo,
        doseMg: 5.0,
        site: InjectionSite.leftAbdomen,
        createdAt: now,
      ),
    );

    // En yeni en başta olmalı
    expect(controller.injections.first.doseMg, 5.0);
    expect(controller.injections.last.doseMg, 2.5);

    // Eski enjeksiyonu güncelle
    await controller.updateInjection(oldInj.copyWith(note: 'Eski not eklendi'));
    expect(controller.injections.last.note, 'Eski not eklendi');

    // Kilo ekleyip -5 kg kilometre taşı kutlamasını tetikle
    await controller.addWeight(
      WeightLog(timestamp: eightMonthsAgo, weightKg: 99, createdAt: now),
    );
    await controller.addWeight(
      WeightLog(timestamp: now, weightKg: 94, createdAt: now),
    );
    expect(controller.pendingCelebration?.id, 'loss_5');

    // Silme testi
    await controller.deleteInjection(oldInj.id!);
    expect(controller.injections.length, 1);
  });

  test('Eldeki Mounjaro mg stoğu yalnızca güncel enjeksiyonda doz kadar düşer',
      () async {
    final repo = _InMemoryRepository();
    final controller = AppDataController(repository: repo);
    final now = DateTime.now();

    await controller.completeOnboarding(
      startingWeightKg: 90,
      currentWeightKg: 90,
      targetWeightKg: 70,
      currentDoseMg: 2.5,
      preferredWeekday: DateTime.sunday,
      preferredHour: 20,
      preferredMinute: 0,
    );
    await controller.saveProfile(
      controller.profile!.copyWith(remainingMg: 10.0),
    );
    expect(controller.profile!.remainingMg, 10.0);

    // Geçmişe dönük enjeksiyon stoğu azaltmamalı
    await controller.addInjection(
      InjectionLog(
        timestamp: now.subtract(const Duration(days: 60)),
        doseMg: 2.5,
        site: InjectionSite.rightAbdomen,
        createdAt: now,
      ),
    );
    expect(controller.profile!.remainingMg, 10.0);

    // Güncel 2,5 mg enjeksiyon -> 10,0 mg - 2,5 mg = 7,5 mg
    await controller.addInjection(
      InjectionLog(
        timestamp: now,
        doseMg: 2.5,
        site: InjectionSite.leftAbdomen,
        createdAt: now,
      ),
    );
    expect(controller.profile!.remainingMg, 7.5);
  });

  test('Takviye hatırlatıcısı Map/JSON dönüşümü ve varsayılan sıklıklar doğru çalışır',
      () {
    final now = DateTime(2026, 12, 8, 9, 0);
    final item = SupplementReminder(
      id: 1,
      name: 'Demir',
      frequency: SupplementFrequency.everyOtherDay,
      hour: 10,
      minute: 0,
      note: 'Aç karnına',
      createdAt: now,
    );
    final fromMap = SupplementReminder.fromMap(item.toMap());
    expect(fromMap.name, 'Demir');
    expect(fromMap.frequency, SupplementFrequency.everyOtherDay);
    expect(fromMap.frequency.intervalDays, 2);

    final fromJson = SupplementReminder.fromJson(item.toJson());
    expect(fromJson.hour, 10);
    expect(fromJson.note, 'Aç karnına');
    expect(kSupplementPresets.any((p) => p.name == 'D Vitamini'), isTrue);
  });
}
