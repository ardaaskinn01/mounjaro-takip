import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/injection_log.dart';

class MedicationLevelDetailScreen extends StatelessWidget {
  const MedicationLevelDetailScreen({
    super.key,
    required this.injectionsDesc,
    this.nextDueDate,
  });

  final List<InjectionLog> injectionsDesc;
  final DateTime? nextDueDate;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final activeNow = HealthMetrics.estimateActiveMgAt(
      injections: injectionsDesc,
      at: now,
    );
    final curve = HealthMetrics.buildMedLevelCurve(
      injections: injectionsDesc,
      now: now,
    );
    final maxCurveMg = curve
        .map((p) => p.estimatedMg)
        .fold<double>(1.0, (a, b) => a > b ? a : b);
    final chartMaxY = (maxCurveMg * 1.15).ceilToDouble().clamp(2.0, 30.0);

    final checkpoints = [
      ('Şu an', now),
      ('24 saat sonra', now.add(const Duration(hours: 24))),
      ('48 saat sonra', now.add(const Duration(hours: 48))),
      ('72 saat sonra', now.add(const Duration(hours: 72))),
      if (nextDueDate != null && nextDueDate!.isAfter(now))
        ('Sonraki doz günü', nextDueDate!),
    ];

    final contributing = injectionsDesc.where((inj) {
      if (inj.timestamp.isAfter(now)) return false;
      return now.difference(inj.timestamp).inDays <= 28;
    }).toList();

    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(title: const Text('Tahmini İlaç Düzeyi')),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Vücuttaki Tahmini Aktif Miktar',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '~${formatDecimal(activeNow)} mg',
                    style: AppTextStyles.numeric(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: AppColors.positiveGreen,
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (injectionsDesc.isNotEmpty)
                    SizedBox(
                      height: 170,
                      child: LineChart(
                        LineChartData(
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: chartMaxY / 2,
                            getDrawingHorizontalLine: (_) => FlLine(
                              color: AppColors.cardBorder.withValues(alpha: 0.6),
                              strokeWidth: 1,
                            ),
                          ),
                          borderData: FlBorderData(show: false),
                          minY: 0,
                          maxY: chartMaxY,
                          titlesData: FlTitlesData(
                            topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 38,
                                interval: chartMaxY / 2,
                                getTitlesWidget: (val, _) => Text(
                                  '${val.toStringAsFixed(0)} mg',
                                  style: AppTextStyles.numeric(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w500,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 22,
                                interval: 5,
                                getTitlesWidget: (val, _) {
                                  final label = switch (val.round()) {
                                    0 => '-5 gün',
                                    10 => 'Bugün',
                                    18 => '+4 gün',
                                    _ => '',
                                  };
                                  if (label.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6),
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 10,
                                        color: label == 'Bugün'
                                            ? AppColors.textPrimary
                                            : AppColors.textMuted,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          lineTouchData: LineTouchData(
                            touchTooltipData: LineTouchTooltipData(
                              getTooltipColor: (_) =>
                                  AppColors.cardSurfaceElevated,
                              getTooltipItems: (spots) {
                                return spots.map((s) {
                                  final idx =
                                      s.spotIndex.clamp(0, curve.length - 1);
                                  final pt = curve[idx];
                                  return LineTooltipItem(
                                    '${formatShortDateTr(pt.time)}\n${formatDecimal(pt.estimatedMg)} mg',
                                    AppTextStyles.numeric(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.positiveGreenLight,
                                    ),
                                  );
                                }).toList();
                              },
                            ),
                          ),
                          extraLinesData: ExtraLinesData(
                            verticalLines: [
                              VerticalLine(
                                x: 10,
                                color: AppColors.textMuted,
                                strokeWidth: 1,
                                dashArray: [4, 4],
                              ),
                            ],
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: [
                                for (int i = 0; i < curve.length; i++)
                                  FlSpot(i.toDouble(), curve[i].estimatedMg),
                              ],
                              isCurved: true,
                              color: AppColors.positiveGreen,
                              barWidth: 2.8,
                              dotData: const FlDotData(show: false),
                              belowBarData: BarAreaData(
                                show: true,
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    AppColors.positiveGreen
                                        .withValues(alpha: 0.25),
                                    AppColors.positiveGreen
                                        .withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Saatlik & Günlük Tahmin',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            GlassCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                children: [
                  for (int i = 0; i < checkpoints.length; i++) ...[
                    if (i > 0)
                      const Divider(color: AppColors.cardBorder, height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Text(
                            checkpoints[i].$1,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '~${formatDecimal(HealthMetrics.estimateActiveMgAt(injections: injectionsDesc, at: checkpoints[i].$2))} mg',
                            style: AppTextStyles.numeric(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: i == 0
                                  ? AppColors.positiveGreen
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (contributing.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Etki Eden Son Dozlar',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 8),
              GlassCard(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    for (int i = 0; i < contributing.length; i++) ...[
                      if (i > 0)
                        const Divider(color: AppColors.cardBorder, height: 1),
                      () {
                        final inj = contributing[i];
                        final elapsedHours =
                            now.difference(inj.timestamp).inMinutes / 60.0;
                        final remainingMg = inj.doseMg *
                            math.pow(
                              0.5,
                              elapsedHours /
                                  HealthMetrics.tirzepatideHalfLifeHours,
                            );
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${formatShortDateTr(inj.timestamp)} • ${formatDoseMg(inj.doseMg)}',
                                  style: AppTextStyles.numeric(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                '+${formatDecimal(remainingMg)} mg aktif',
                                style: AppTextStyles.numeric(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      }(),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            const Text(
              'Mounjaro\'nun yaklaşık 5 günlük etki süresine göre hesaplanır. Yalnızca bilgilendirme amaçlıdır, tıbbi tavsiye değildir.',
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textMuted,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
