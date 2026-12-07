import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mounjaro/core/services/backup_service.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/user_profile.dart';
import 'package:mounjaro/data/models/weight_log.dart';

void main() {
  test('Sonraki enjeksiyon geri sayımı ve gecikme durumu doğru hesaplanır', () {
    final now = DateTime(2026, 12, 6, 18, 0);
    final profile = UserProfile(
      startingWeightKg: 95,
      targetWeightKg: 70,
      injectionIntervalDays: 7,
      createdAt: now,
      updatedAt: now,
    );

    final recent = InjectionLog(
      timestamp: now.subtract(const Duration(days: 5)),
      doseMg: 5.0,
      site: InjectionSite.rightAbdomen,
      createdAt: now,
    );
    final scheduled = HealthMetrics.computeCountdown(
      profile: profile,
      injectionsDesc: [recent],
      now: now,
    );
    expect(scheduled.status, InjectionCountdownStatus.scheduled);
    expect(scheduled.remaining.inDays, 2);

    final overdueLog = InjectionLog(
      timestamp: now.subtract(const Duration(days: 9)),
      doseMg: 5.0,
      site: InjectionSite.leftAbdomen,
      createdAt: now,
    );
    final overdue = HealthMetrics.computeCountdown(
      profile: profile,
      injectionsDesc: [overdueLog],
      now: now,
    );
    expect(overdue.status, InjectionCountdownStatus.overdue);
  });

  test('Kilo özeti, rozetler ve tahmini tirzepatide yarı ömrü hesaplanır', () {
    final now = DateTime(2026, 12, 6, 18, 0);
    final profile = UserProfile(
      startingWeightKg: 100,
      targetWeightKg: 70,
      createdAt: now,
      updatedAt: now,
    );

    final weightsDesc = [
      WeightLog(timestamp: now, weightKg: 84, createdAt: now),
      WeightLog(
        timestamp: now.subtract(const Duration(days: 8)),
        weightKg: 85.5,
        createdAt: now,
      ),
    ];

    final summary = HealthMetrics.computeWeightSummary(
      profile: profile,
      weightsDesc: weightsDesc,
      now: now,
    );
    expect(summary.totalLostKg, 16);
    expect(summary.remainingToGoalKg, 14);
    expect(summary.progressFraction, closeTo(16 / 30, 0.001));
    expect(summary.last7DaysDeltaKg, closeTo(-1.5, 0.001));

    // 120 saat (5 gün) önce 10 mg -> tahmini aktif seviye 5.0 mg olmalı
    final active = HealthMetrics.estimateActiveMgAt(
      injections: [
        InjectionLog(
          timestamp: now.subtract(const Duration(hours: 120)),
          doseMg: 10,
          site: InjectionSite.rightAbdomen,
          createdAt: now,
        ),
      ],
      at: now,
    );
    expect(active, closeTo(5.0, 0.01));
  });

  test('VKİ, bel/basen oranı ve doz geçişleri doğru hesaplanır', () {
    final now = DateTime(2026, 12, 6, 18, 0);
    final bmi = HealthMetrics.computeBmi(weightKg: 70, heightCm: 170);
    expect(bmi, closeTo(24.22, 0.05));
    expect(HealthMetrics.bmiCategoryTr(bmi!), 'Normal');

    final measurementsDesc = [
      BodyMeasurementLog(
        timestamp: now,
        waistCm: 80,
        hipCm: 100,
        createdAt: now,
      ),
      BodyMeasurementLog(
        timestamp: now.subtract(const Duration(days: 200)),
        waistCm: 92,
        hipCm: 110,
        createdAt: now,
      ),
    ];
    expect(HealthMetrics.computeTotalWaistLostCm(measurementsDesc), 12);
    expect(HealthMetrics.computeTotalHipLostCm(measurementsDesc), 10);
    expect(HealthMetrics.computeLatestWaistHipRatio(measurementsDesc), 0.8);

    final injectionsDesc = [
      InjectionLog(
        timestamp: now.subtract(const Duration(days: 10)),
        doseMg: 5.0,
        site: InjectionSite.leftAbdomen,
        createdAt: now,
      ),
      InjectionLog(
        timestamp: now.subtract(const Duration(days: 24)),
        doseMg: 2.5,
        site: InjectionSite.rightAbdomen,
        createdAt: now,
      ),
    ];
    final transitions = HealthMetrics.findDoseTransitions(injectionsDesc);
    expect(transitions.length, 2);
    expect(transitions.first.doseMg, 2.5);
    expect(transitions.last.doseMg, 5.0);
    expect(
      HealthMetrics.findDoseAtDate(
        date: now.subtract(const Duration(days: 15)),
        injectionsDesc: injectionsDesc,
      ),
      2.5,
    );
  });

  test('Haftalık ortalama hız, tahmini hedef tarihi ve klinik rapor üretilir',
      () async {
    await initializeDateFormatting('tr_TR');
    final now = DateTime(2026, 12, 7, 12, 0);
    final profile = UserProfile(
      startingWeightKg: 90,
      targetWeightKg: 70,
      heightCm: 170,
      createdAt: now,
      updatedAt: now,
    );
    // 10 haftada 10 kg düşüş -> -1,0 kg/hafta, kalan 10 kg -> 10 hafta sonra hedef
    final weightsDesc = [
      WeightLog(timestamp: now, weightKg: 80, createdAt: now),
      WeightLog(
        timestamp: now.subtract(const Duration(days: 70)),
        weightKg: 90,
        createdAt: now,
      ),
    ];

    final summary = HealthMetrics.computeWeightSummary(
      profile: profile,
      weightsDesc: weightsDesc,
      now: now,
    );
    expect(summary.weeklyAvgRateKg, closeTo(-1.0, 0.01));
    expect(
      summary.estimatedGoalDate,
      now.add(const Duration(days: 70)),
    );

    final report = BackupService.buildClinicalSummaryText(
      profile: profile,
      weightsDesc: weightsDesc,
      injectionsDesc: const [],
      measurementsDesc: const [],
      sideEffectsDesc: const [],
    );
    expect(report, contains('MOUNJARO TAKİP - KLİNİK ÖZET RAPORU'));
    expect(report, contains('Haftalık Ortalama Hız'));
  });
}
