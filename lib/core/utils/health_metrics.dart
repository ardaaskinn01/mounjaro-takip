import 'dart:math' as math;

import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/user_profile.dart';
import 'package:mounjaro/data/models/weight_log.dart';

enum InjectionCountdownStatus {
  scheduled,
  dueToday,
  overdue,
}

class InjectionCountdownInfo {
  const InjectionCountdownInfo({
    required this.nextDueDate,
    required this.remaining,
    required this.status,
    required this.hasPriorInjection,
  });

  final DateTime nextDueDate;
  final Duration remaining;
  final InjectionCountdownStatus status;
  final bool hasPriorInjection;
}

class WeightSummary {
  const WeightSummary({
    required this.startingKg,
    required this.currentKg,
    required this.targetKg,
    required this.totalLostKg,
    required this.remainingToGoalKg,
    required this.progressFraction,
    this.last7DaysDeltaKg,
    this.weeklyAvgRateKg,
    this.estimatedGoalDate,
  });

  final double startingKg;
  final double currentKg;
  final double targetKg;
  final double totalLostKg;
  final double remainingToGoalKg;
  final double progressFraction; // 0.0 .. 1.0
  final double? last7DaysDeltaKg; // negatifse kilo verilmiş
  final double? weeklyAvgRateKg; // negatifse kilo verilmiş (kg/hafta)
  final DateTime? estimatedGoalDate;
}

class MilestoneBadge {
  const MilestoneBadge({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.unlocked,
  });

  final String id;
  final String title;
  final String subtitle;
  final bool unlocked;
}

class MedLevelPoint {
  const MedLevelPoint({required this.time, required this.estimatedMg});

  final DateTime time;
  final double estimatedMg;
}

class HealthMetrics {
  HealthMetrics._();

  /// Tirzepatide yaklaşık yarı ömrü (~5 gün = 120 saat).
  static const double tirzepatideHalfLifeHours = 120.0;

  static InjectionCountdownInfo computeCountdown({
    required UserProfile profile,
    required List<InjectionLog> injectionsDesc,
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final bool hasPrior = injectionsDesc.isNotEmpty;
    late final DateTime nextDue;

    if (hasPrior) {
      final latest = injectionsDesc.reduce(
        (a, b) => a.timestamp.isAfter(b.timestamp) ? a : b,
      );
      nextDue = latest.timestamp.add(
        Duration(days: profile.injectionIntervalDays),
      );
    } else {
      nextDue = _nextPreferredDate(profile, current);
    }

    final diff = nextDue.difference(current);
    final isSameDay = nextDue.year == current.year &&
        nextDue.month == current.month &&
        nextDue.day == current.day;

    final InjectionCountdownStatus status;
    if (diff.isNegative && !isSameDay) {
      status = InjectionCountdownStatus.overdue;
    } else if (isSameDay || diff.inHours <= 24) {
      status = diff.isNegative
          ? InjectionCountdownStatus.overdue
          : InjectionCountdownStatus.dueToday;
    } else {
      status = InjectionCountdownStatus.scheduled;
    }

    return InjectionCountdownInfo(
      nextDueDate: nextDue,
      remaining: diff,
      status: status,
      hasPriorInjection: hasPrior,
    );
  }

  static DateTime _nextPreferredDate(UserProfile profile, DateTime from) {
    var candidate = DateTime(
      from.year,
      from.month,
      from.day,
      profile.preferredInjectionHour,
      profile.preferredInjectionMinute,
    );
    var daysAhead =
        (profile.preferredInjectionWeekday - candidate.weekday) % 7;
    if (daysAhead < 0) daysAhead += 7;
    candidate = candidate.add(Duration(days: daysAhead));
    if (candidate.isBefore(from)) {
      candidate = candidate.add(const Duration(days: 7));
    }
    return candidate;
  }

  static WeightSummary computeWeightSummary({
    required UserProfile profile,
    required List<WeightLog> weightsDesc,
    DateTime? now,
  }) {
    final currentKg = weightsDesc.isNotEmpty
        ? weightsDesc.first.weightKg
        : profile.startingWeightKg;
    final totalLost = profile.startingWeightKg - currentKg;
    final totalGoalDelta = profile.startingWeightKg - profile.targetWeightKg;
    final remaining = currentKg - profile.targetWeightKg;

    double progress = 0.0;
    if (totalGoalDelta > 0) {
      progress = (totalLost / totalGoalDelta).clamp(0.0, 1.0);
    } else if (remaining <= 0) {
      progress = 1.0;
    }

    double? last7DaysDelta;
    if (weightsDesc.length >= 2) {
      final cutoff = (now ?? DateTime.now()).subtract(const Duration(days: 7));
      // En az 7 gün önceki veya en eski karşılaştırılabilir kaydı bul.
      WeightLog? baseline;
      for (final w in weightsDesc.skip(1)) {
        baseline = w;
        if (!w.timestamp.isAfter(cutoff)) {
          break;
        }
      }
      if (baseline != null) {
        last7DaysDelta = currentKg - baseline.weightKg;
      }
    }

    double? weeklyAvgRateKg;
    DateTime? estimatedGoalDate;
    final referenceNow = now ?? DateTime.now();
    if (weightsDesc.length >= 2) {
      final oldest = weightsDesc.last;
      final newest = weightsDesc.first;
      final spanDays = newest.timestamp.difference(oldest.timestamp).inDays;
      if (spanDays >= 7) {
        final weeks = spanDays / 7.0;
        weeklyAvgRateKg = (newest.weightKg - oldest.weightKg) / weeks;
        if (remaining > 0 && weeklyAvgRateKg < -0.05) {
          final weeksNeeded = remaining / weeklyAvgRateKg.abs();
          if (weeksNeeded <= 260) {
            estimatedGoalDate =
                referenceNow.add(Duration(days: (weeksNeeded * 7).round()));
          }
        }
      }
    }

    return WeightSummary(
      startingKg: profile.startingWeightKg,
      currentKg: currentKg,
      targetKg: profile.targetWeightKg,
      totalLostKg: totalLost,
      remainingToGoalKg: remaining,
      progressFraction: progress,
      last7DaysDeltaKg: last7DaysDelta,
      weeklyAvgRateKg: weeklyAvgRateKg,
      estimatedGoalDate: estimatedGoalDate,
    );
  }

  /// Belirli bir andaki tahmini aktif tirzepatide miktarını (mg) hesaplar.
  static double estimateActiveMgAt({
    required List<InjectionLog> injections,
    required DateTime at,
  }) {
    double total = 0.0;
    for (final inj in injections) {
      if (inj.timestamp.isAfter(at)) continue;
      final elapsedHours = at.difference(inj.timestamp).inMinutes / 60.0;
      if (elapsedHours > 24 * 35) continue; // 7 yarı ömür sonrası ihmal edilebilir
      final factor = math.pow(0.5, elapsedHours / tirzepatideHalfLifeHours);
      total += inj.doseMg * factor;
    }
    return total;
  }

  /// Son 5 gün ve gelecek 4 gün için tahmini ilaç seviyesi eğrisi üretir.
  static List<MedLevelPoint> buildMedLevelCurve({
    required List<InjectionLog> injections,
    DateTime? now,
  }) {
    final anchor = now ?? DateTime.now();
    final start = anchor.subtract(const Duration(days: 5));
    const totalSteps = 18; // Her 12 saatte bir nokta (9 gün)
    return List.generate(totalSteps + 1, (i) {
      final t = start.add(Duration(hours: i * 12));
      return MedLevelPoint(
        time: t,
        estimatedMg: estimateActiveMgAt(injections: injections, at: t),
      );
    });
  }

  static double? computeTotalWaistLostCm(
    List<BodyMeasurementLog> measurementsDesc,
  ) {
    final withWaist =
        measurementsDesc.where((m) => m.waistCm != null).toList();
    if (withWaist.length < 2) return null;
    final latest = withWaist.first.waistCm!;
    final earliest = withWaist.last.waistCm!;
    return earliest - latest;
  }

  static double? computeTotalHipLostCm(
    List<BodyMeasurementLog> measurementsDesc,
  ) {
    final withHip = measurementsDesc.where((m) => m.hipCm != null).toList();
    if (withHip.length < 2) return null;
    return withHip.last.hipCm! - withHip.first.hipCm!;
  }

  static double? computeBmi({
    required double? weightKg,
    required double? heightCm,
  }) {
    if (weightKg == null || heightCm == null || heightCm <= 0) return null;
    final hMeters = heightCm / 100.0;
    return weightKg / (hMeters * hMeters);
  }

  static String bmiCategoryTr(double bmi) {
    if (bmi < 18.5) return 'Zayıf';
    if (bmi < 25.0) return 'Normal';
    if (bmi < 30.0) return 'Fazla Kilolu';
    if (bmi < 35.0) return '1. Derece';
    if (bmi < 40.0) return '2. Derece';
    return '3. Derece';
  }

  static double? computeLatestWaistHipRatio(
    List<BodyMeasurementLog> measurementsDesc,
  ) {
    double? latestWaist;
    double? latestHip;
    for (final m in measurementsDesc) {
      latestWaist ??= m.waistCm;
      latestHip ??= m.hipCm;
      if (latestWaist != null && latestHip != null) break;
    }
    if (latestWaist == null || latestHip == null || latestHip <= 0) {
      return null;
    }
    return latestWaist / latestHip;
  }

  /// Verilen tarihte aktif olan Mounjaro dozunu (mg) döndürür.
  static double? findDoseAtDate({
    required DateTime date,
    required List<InjectionLog> injectionsDesc,
  }) {
    for (final inj in injectionsDesc) {
      if (!inj.timestamp.isAfter(date)) {
        return inj.doseMg;
      }
    }
    return null;
  }

  /// Kronolojik enjeksiyon listesinden dozun değiştiği geçiş kayıtlarını çıkarır.
  static List<InjectionLog> findDoseTransitions(
    List<InjectionLog> injectionsDesc,
  ) {
    final asc = injectionsDesc.reversed.toList();
    final transitions = <InjectionLog>[];
    double? prevDose;
    for (final inj in asc) {
      if (prevDose == null || inj.doseMg != prevDose) {
        transitions.add(inj);
        prevDose = inj.doseMg;
      }
    }
    return transitions;
  }

  static List<MilestoneBadge> computeMilestones({
    required WeightSummary weightSummary,
    required List<InjectionLog> injections,
    required List<BodyMeasurementLog> measurementsDesc,
  }) {
    final lostKg = weightSummary.totalLostKg;
    final pctBodyWeight = weightSummary.startingKg > 0
        ? (lostKg / weightSummary.startingKg) * 100
        : 0.0;
    final waistLost = computeTotalWaistLostCm(measurementsDesc) ?? 0.0;

    return [
      MilestoneBadge(
        id: 'loss_5',
        title: '-5 kg',
        subtitle: 'İlk büyük adım',
        unlocked: lostKg >= 5,
      ),
      MilestoneBadge(
        id: 'loss_10',
        title: '-10 kg',
        subtitle: 'Çift haneli başarı',
        unlocked: lostKg >= 10,
      ),
      MilestoneBadge(
        id: 'loss_15',
        title: '-15 kg',
        subtitle: 'Harika dönüşüm',
        unlocked: lostKg >= 15,
      ),
      MilestoneBadge(
        id: 'pct_10',
        title: '-%10 Vücut',
        subtitle: 'Başlangıca göre %10',
        unlocked: pctBodyWeight >= 10,
      ),
      MilestoneBadge(
        id: 'half_goal',
        title: 'Yarı Yol',
        subtitle: 'Hedefin %50\'si tamam',
        unlocked: weightSummary.progressFraction >= 0.5,
      ),
      MilestoneBadge(
        id: 'waist_5',
        title: '5 cm Bel',
        subtitle: 'Bel çevresinde incelme',
        unlocked: waistLost >= 5,
      ),
      MilestoneBadge(
        id: 'consistent_4',
        title: '4+ Doz',
        subtitle: 'Düzenli takip',
        unlocked: injections.length >= 4,
      ),
    ];
  }
}
