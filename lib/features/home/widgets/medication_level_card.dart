import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/injection_log.dart';

class MedicationLevelCard extends StatelessWidget {
  const MedicationLevelCard({
    super.key,
    required this.injectionsDesc,
  });

  final List<InjectionLog> injectionsDesc;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final activeMg = HealthMetrics.estimateActiveMgAt(
      injections: injectionsDesc,
      at: now,
    );
    final curve = HealthMetrics.buildMedLevelCurve(
      injections: injectionsDesc,
      now: now,
    );
    final maxMg = curve
        .map((p) => p.estimatedMg)
        .fold<double>(1.0, (a, b) => a > b ? a : b);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.science_outlined,
                size: 18,
                color: AppColors.accentOrangeSoft,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Tahmini İlaç Seviyesi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.accentOrange.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '~${formatDecimal(activeMg)} mg',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.accentOrangeSoft,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (injectionsDesc.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'Tahmini yarı ömür eğrisini görmek için en az bir enjeksiyon kaydı ekle.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            )
          else
            SizedBox(
              height: 92,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineTouchData: const LineTouchData(enabled: false),
                  minY: 0,
                  maxY: maxMg * 1.15,
                  extraLinesData: ExtraLinesData(
                    verticalLines: [
                      // Bugünü işaretleyen çizgi (index 10 = +5 gün = şimdi)
                      VerticalLine(
                        x: 10,
                        color: Colors.white38,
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
                      color: AppColors.accentOrangeSoft,
                      barWidth: 2.5,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.accentOrange.withValues(alpha: 0.30),
                            AppColors.accentOrange.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 8),
          const Text(
            'Tirzepatide ~5 günlük (120 saat) yarı ömrü baz alınarak hesaplanır. Yalnızca bilgilendirme amaçlıdır, tıbbi tavsiye değildir.',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
