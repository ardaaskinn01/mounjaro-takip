import 'package:flutter/foundation.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/side_effect_log.dart';
import 'package:mounjaro/data/models/user_profile.dart';
import 'package:mounjaro/data/models/weight_log.dart';
import 'package:mounjaro/data/repositories/mounjaro_repository.dart';

/// Uygulama genelinde profil ve tüm takip kayıtlarını senkronize tutar.
class AppDataController extends ChangeNotifier {
  AppDataController({MounjaroRepository? repository})
      : _repo = repository ?? MounjaroRepository.instance;

  final MounjaroRepository _repo;

  bool _isLoading = true;
  UserProfile? _profile;
  List<InjectionLog> _injections = const [];
  List<WeightLog> _weights = const [];
  List<BodyMeasurementLog> _measurements = const [];
  List<SideEffectLog> _sideEffects = const [];

  bool get isLoading => _isLoading;
  UserProfile? get profile => _profile;
  bool get needsOnboarding => !_isLoading && _profile == null;

  List<InjectionLog> get injections => _injections;
  List<WeightLog> get weights => _weights;
  List<BodyMeasurementLog> get measurements => _measurements;
  List<SideEffectLog> get sideEffects => _sideEffects;

  /// En güncel kilo kaydı; yoksa profildeki başlangıç kilosunu döndürür.
  double? get currentWeightKg {
    if (_weights.isNotEmpty) return _weights.first.weightKg;
    return _profile?.startingWeightKg;
  }

  InjectionLog? get latestInjection =>
      _injections.isNotEmpty ? _injections.first : null;

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    final results = await Future.wait([
      _repo.getUserProfile(),
      _repo.getInjections(),
      _repo.getWeights(),
      _repo.getMeasurements(),
      _repo.getSideEffects(),
    ]);

    _profile = results[0] as UserProfile?;
    _injections = results[1] as List<InjectionLog>;
    _weights = results[2] as List<WeightLog>;
    _measurements = results[3] as List<BodyMeasurementLog>;
    _sideEffects = results[4] as List<SideEffectLog>;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> completeOnboarding({
    required double startingWeightKg,
    required double currentWeightKg,
    required double targetWeightKg,
    double? heightCm,
    required double currentDoseMg,
    required int preferredWeekday,
    required int preferredHour,
    required int preferredMinute,
  }) async {
    final now = DateTime.now();
    final profile = UserProfile(
      startingWeightKg: startingWeightKg,
      targetWeightKg: targetWeightKg,
      heightCm: heightCm,
      currentDoseMg: currentDoseMg,
      preferredInjectionWeekday: preferredWeekday,
      preferredInjectionHour: preferredHour,
      preferredInjectionMinute: preferredMinute,
      createdAt: now,
      updatedAt: now,
    );
    await _repo.saveUserProfile(profile);

    // Güncel kilo girildiyse ilk kilo kaydı olarak ekle.
    await _repo.insertWeight(
      WeightLog(
        timestamp: now,
        weightKg: currentWeightKg,
        note: 'İlk kurulum güncel kilosu',
        createdAt: now,
      ),
    );

    await loadAll();
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _repo.saveUserProfile(profile);
    await loadAll();
  }

  Future<InjectionLog> addInjection(InjectionLog log) async {
    final saved = await _repo.insertInjection(log);
    _injections = await _repo.getInjections();
    notifyListeners();
    return saved;
  }

  Future<void> deleteInjection(int id) async {
    await _repo.deleteInjection(id);
    _injections = await _repo.getInjections();
    notifyListeners();
  }

  Future<WeightLog> addWeight(WeightLog log) async {
    final saved = await _repo.insertWeight(log);
    _weights = await _repo.getWeights();
    notifyListeners();
    return saved;
  }

  Future<void> deleteWeight(int id) async {
    await _repo.deleteWeight(id);
    _weights = await _repo.getWeights();
    notifyListeners();
  }

  Future<BodyMeasurementLog> addMeasurement(BodyMeasurementLog log) async {
    final saved = await _repo.insertMeasurement(log);
    _measurements = await _repo.getMeasurements();
    notifyListeners();
    return saved;
  }

  Future<void> deleteMeasurement(int id) async {
    await _repo.deleteMeasurement(id);
    _measurements = await _repo.getMeasurements();
    notifyListeners();
  }

  Future<SideEffectLog> addSideEffect(SideEffectLog log) async {
    final saved = await _repo.insertSideEffect(log);
    _sideEffects = await _repo.getSideEffects();
    notifyListeners();
    return saved;
  }

  Future<void> deleteSideEffect(int id) async {
    await _repo.deleteSideEffect(id);
    _sideEffects = await _repo.getSideEffects();
    notifyListeners();
  }
}
