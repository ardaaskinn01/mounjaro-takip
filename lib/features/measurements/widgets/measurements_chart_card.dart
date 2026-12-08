import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';

class MeasurementsChartCard extends StatelessWidget {
  const MeasurementsChartCard({
    super.key,
    required this.measurementsDesc,
    this.bmi,
    this.whr,
  });

  final List<BodyMeasurementLog> measurementsDesc;
  final double? bmi;
  final double? whr;

  @override
  Widget build(BuildContext context) {
    final waistLost = HealthMetrics.computeTotalWaistLostCm(measurementsDesc);
    final hipLost = HealthMetrics.computeTotalHipLostCm(measurementsDesc);
    final asc = measurementsDesc.reversed.toList();

    final waistPoints = <FlSpot>[];
    final hipPoints = <FlSpot>[];
    for (int i = 0; i < asc.length; i++) {
      final m = asc[i];
      if (m.waistCm != null) waistPoints.add(FlSpot(i.toDouble(), m.waistCm!));
      if (m.hipCm != null) hipPoints.add(FlSpot(i.toDouble(), m.hipCm!));
    }

    final hasChart = waistPoints.length >= 2 || hipPoints.length >= 2;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bel ve Basen Değişimi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          if (bmi != null || whr != null) ...[
            Text(
              [
                if (bmi != null)
                  'VKİ: ${formatDecimal(bmi!)} (${HealthMetrics.bmiCategoryTr(bmi!)})',
                if (whr != null)
                  'Bel/Basen: ${formatDecimal(whr!, decimals: 2)}',
              ].join('  •  '),
              style: AppTextStyles.numeric(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 12),
          ],
          Row(
            children: [
              Expanded(
                child: _CmSummaryBox(
                  label: 'Bel İncelmesi',
                  cmLost: waistLost,
                  color: AppColors.positiveGreenLight,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _CmSummaryBox(
                  label: 'Basen İncelmesi',
                  cmLost: hipLost,
                  color: AppColors.accentOrangeSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (!hasChart)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'Bel/basen grafiği için en az 2 ölçüm kaydı ekle.',
                style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
              ),
            )
          else ...[
            SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (v) => FlLine(
                      color: AppColors.cardBorder.withValues(alpha: 0.6),
                      strokeWidth: 1,
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 34,
                        getTitlesWidget: (v, _) => Text(
                          v.toInt().toString(),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => AppColors.espressoBlack,
                      getTooltipItems: (spots) {
                        return spots.map((s) {
                          final idx = s.x.toInt().clamp(0, asc.length - 1);
                          final dt = asc[idx].timestamp;
                          final isWaist = s.barIndex == 0 &&
                              waistPoints.length >= 2;
                          return LineTooltipItem(
                            '${formatShortDateTr(dt)}\n${isWaist ? 'Bel' : 'Basen'}: ${formatDecimal(s.y)} cm',
                            TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: isWaist
                                  ? AppColors.positiveGreenLight
                                  : AppColors.accentOrangeSoft,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  lineBarsData: [
                    if (waistPoints.length >= 2)
                      LineChartBarData(
                        spots: waistPoints,
                        isCurved: true,
                        color: AppColors.positiveGreen,
                        barWidth: 2.8,
                        dotData: const FlDotData(show: true),
                      ),
                    if (hipPoints.length >= 2)
                      LineChartBarData(
                        spots: hipPoints,
                        isCurved: true,
                        color: AppColors.accentOrangeSoft,
                        barWidth: 2.8,
                        dotData: const FlDotData(show: true),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                _DotLegend(color: AppColors.positiveGreen, label: 'Bel (cm)'),
                SizedBox(width: 14),
                _DotLegend(
                  color: AppColors.accentOrangeSoft,
                  label: 'Basen (cm)',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CmSummaryBox extends StatelessWidget {
  const _CmSummaryBox({
    required this.label,
    required this.cmLost,
    required this.color,
  });

  final String label;
  final double? cmLost;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = cmLost == null
        ? '—'
        : '${cmLost! >= 0 ? '-' : '+'}${formatDecimal(cmLost!.abs())} cm';
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardSurfaceElevated,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            text,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: (cmLost ?? 0) > 0 ? AppColors.positiveGreenLight : color,
            ),
          ),
        ],
      ),
    );
  }
}

class _DotLegend extends StatelessWidget {
  const _DotLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
