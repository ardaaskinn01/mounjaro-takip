import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:mounjaro/core/services/notification_service.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/side_effect_log.dart';
import 'package:mounjaro/data/models/supplement_reminder.dart';
import 'package:mounjaro/data/models/user_profile.dart';
import 'package:mounjaro/data/models/weight_log.dart';
import 'package:mounjaro/data/repositories/mounjaro_repository.dart';

/// Uygulama genelinde profil ve tüm takip kayıtlarını senkronize tutar.
class AppDataController extends ChangeNotifier {
  AppDataController({MounjaroRepository? repository})
      : _repo = repository ?? MounjaroRepository.instance;

  final MounjaroRepository _repo;

  bool _isLoading = true;
  String? _loadError;
  UserProfile? _profile;
  List<InjectionLog> _injections = const [];
  List<WeightLog> _weights = const [];
  List<BodyMeasurementLog> _measurements = const [];
  List<SideEffectLog> _sideEffects = const [];
  List<SupplementReminder> _supplements = const [];
  Set<String>? _knownUnlockedIds;
  MilestoneBadge? _pendingCelebration;

  bool get isLoading => _isLoading;
  String? get loadError => _loadError;
  UserProfile? get profile => _profile;
  bool get needsOnboarding =>
      !_isLoading && _loadError == null && _profile == null;
  MilestoneBadge? get pendingCelebration => _pendingCelebration;

  void dismissCelebration() {
    _pendingCelebration = null;
    notifyListeners();
  }

  List<InjectionLog> get injections => _injections;
  List<WeightLog> get weights => _weights;
  List<BodyMeasurementLog> get measurements => _measurements;
  List<SideEffectLog> get sideEffects => _sideEffects;
  List<SupplementReminder> get supplements => _supplements;

  /// En güncel kilo kaydı; yoksa profildeki başlangıç kilosunu döndürür.
  double? get currentWeightKg {
    if (_weights.isNotEmpty) return _weights.first.weightKg;
    return _profile?.startingWeightKg;
  }

  InjectionLog? get latestInjection =>
      _injections.isNotEmpty ? _injections.first : null;

  Future<void> loadAll() async {
    _isLoading = true;
    _loadError = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _repo.getUserProfile(),
        _repo.getInjections(),
        _repo.getWeights(),
        _repo.getMeasurements(),
        _repo.getSideEffects(),
        _repo.getSupplements(),
      ]);

      _profile = results[0] as UserProfile?;
      _injections = results[1] as List<InjectionLog>;
      _weights = results[2] as List<WeightLog>;
      _measurements = results[3] as List<BodyMeasurementLog>;
      _sideEffects = results[4] as List<SideEffectLog>;
      _supplements = results[5] as List<SupplementReminder>;
      _knownUnlockedIds ??= _computeUnlockedIds();
    } catch (e) {
      debugPrint('AppDataController.loadAll error: $e');
      _loadError = 'Veriler yüklenirken bir sorun oluştu.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Set<String> _computeUnlockedIds() {
    final p = _profile;
    if (p == null) return {};
    final summary = HealthMetrics.computeWeightSummary(
      profile: p,
      weightsDesc: _weights,
    );
    final badges = HealthMetrics.computeMilestones(
      weightSummary: summary,
      injections: _injections,
      measurementsDesc: _measurements,
    );
    final unlocked = badges.where((b) => b.unlocked).map((b) => b.id).toSet();
    if (summary.remainingToGoalKg <= 0) {
      unlocked.add('goal_reached');
    }
    return unlocked;
  }

  void _checkNewMilestones() {
    final p = _profile;
    if (p == null) return;
    final summary = HealthMetrics.computeWeightSummary(
      profile: p,
      weightsDesc: _weights,
    );
    final badges = HealthMetrics.computeMilestones(
      weightSummary: summary,
      injections: _injections,
      measurementsDesc: _measurements,
    );
    final known = _knownUnlockedIds ?? <String>{};

    if (summary.remainingToGoalKg <= 0 && !known.contains('goal_reached')) {
      known.add('goal_reached');
      _pendingCelebration = const MilestoneBadge(
        id: 'goal_reached',
        title: 'Hedefe Ulaşıldı!',
        subtitle: 'Harika bir azimle hedef kilona ulaştın!',
        unlocked: true,
      );
      HapticFeedback.heavyImpact();
      return;
    }

    for (final badge in badges.reversed) {
      if (badge.unlocked && !known.contains(badge.id)) {
        known.add(badge.id);
        _pendingCelebration = badge;
        HapticFeedback.heavyImpact();
        break;
      }
    }
    _knownUnlockedIds = known;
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
    await NotificationService.instance.requestPermissions();
    await _rescheduleNotifications();
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _repo.saveUserProfile(profile);
    await loadAll();
    if (profile.reminderEnabled) {
      await NotificationService.instance.requestPermissions();
    }
    await _rescheduleNotifications();
  }

  Future<InjectionLog> addInjection(
    InjectionLog log, {
    bool decrementStock = true,
  }) async {
    final saved = await _repo.insertInjection(log);
    _injections = await _repo.getInjections();

    // Yalnızca güncel/yeni enjeksiyonlarda (geçmişe dönük olmayanlarda) eldeki dozdan düş.
    final isRecent = !log.timestamp.isBefore(
      DateTime.now().subtract(const Duration(hours: 24)),
    );
    final p = _profile;
    if (decrementStock &&
        isRecent &&
        p != null &&
        p.remainingMg != null &&
        p.remainingMg! > 0) {
      final nextRemaining = (p.remainingMg! - log.doseMg).clamp(0.0, 999.0);
      _profile = await _repo.saveUserProfile(
        p.copyWith(remainingMg: nextRemaining),
      );
    }

    notifyListeners();
    await _rescheduleNotifications();
    await NotificationService.instance.schedulePostInjectionCheck(saved);
    return saved;
  }

  Future<void> updateInjection(InjectionLog log) async {
    await _repo.updateInjection(log);
    _injections = await _repo.getInjections();
    notifyListeners();
    await _rescheduleNotifications();
  }

  Future<void> deleteInjection(int id) async {
    await _repo.deleteInjection(id);
    _injections = await _repo.getInjections();
    notifyListeners();
    await _rescheduleNotifications();
  }

  /// Haftalık enjeksiyon sihirbazındaki toplu ekleme, güncelleme ve silmeleri
  /// tek seferde işler (stoktan düşmez, en sonda bildirimleri bir kez günceller).
  Future<void> syncWizardInjections({
    required List<InjectionLog> toInsert,
    required List<InjectionLog> toUpdate,
    required List<int> toDeleteIds,
  }) async {
    for (final item in toInsert) {
      await _repo.insertInjection(item);
    }
    for (final item in toUpdate) {
      await _repo.updateInjection(item);
    }
    for (final id in toDeleteIds) {
      await _repo.deleteInjection(id);
    }
    _injections = await _repo.getInjections();
    notifyListeners();
    await _rescheduleNotifications();
  }

  Future<void> _rescheduleNotifications() async {
    final p = _profile;
    if (p == null) return;
    await NotificationService.instance.rescheduleAll(
      profile: p,
      latestInjection: latestInjection,
    );
  }

  Future<WeightLog> addWeight(WeightLog log) async {
    final saved = await _repo.insertWeight(log);
    _weights = await _repo.getWeights();
    _checkNewMilestones();
    notifyListeners();
    return saved;
  }

  Future<void> updateWeight(WeightLog log) async {
    await _repo.updateWeight(log);
    _weights = await _repo.getWeights();
    _checkNewMilestones();
    notifyListeners();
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

  Future<void> updateMeasurement(BodyMeasurementLog log) async {
    await _repo.updateMeasurement(log);
    _measurements = await _repo.getMeasurements();
    notifyListeners();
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

  Future<void> updateSideEffect(SideEffectLog log) async {
    await _repo.updateSideEffect(log);
    _sideEffects = await _repo.getSideEffects();
    notifyListeners();
  }

  Future<void> deleteSideEffect(int id) async {
    await _repo.deleteSideEffect(id);
    _sideEffects = await _repo.getSideEffects();
    notifyListeners();
  }

  Future<SupplementReminder> addSupplement(SupplementReminder item) async {
    final saved = await _repo.insertSupplement(item);
    _supplements = await _repo.getSupplements();
    notifyListeners();
    await NotificationService.instance.requestPermissions();
    await NotificationService.instance.rescheduleSupplements(_supplements);
    return saved;
  }

  Future<void> updateSupplement(SupplementReminder item) async {
    await _repo.updateSupplement(item);
    _supplements = await _repo.getSupplements();
    notifyListeners();
    await NotificationService.instance.rescheduleSupplements(_supplements);
  }

  Future<void> deleteSupplement(int id) async {
    await _repo.deleteSupplement(id);
    _supplements = await _repo.getSupplements();
    notifyListeners();
    await NotificationService.instance.rescheduleSupplements(_supplements);
  }
}
