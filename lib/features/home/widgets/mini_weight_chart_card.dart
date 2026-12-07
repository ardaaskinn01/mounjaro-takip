import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/weight_log.dart';

class MiniWeightChartCard extends StatelessWidget {
  const MiniWeightChartCard({
    super.key,
    required this.weightsDesc,
    required this.onSeeAllTap,
  });

  final List<WeightLog> weightsDesc;
  final VoidCallback onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    final recentAsc = weightsDesc.take(12).toList().reversed.toList();

    return InkWell(
      onTap: onSeeAllTap,
      borderRadius: BorderRadius.circular(16),
      child: GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Kilo Trendi',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              TextButton(
                onPressed: onSeeAllTap,
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.accentOrangeSoft,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Tümünü Gör →'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (recentAsc.length < 2)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                recentAsc.isEmpty
                    ? 'Trend grafiği için henüz kilo kaydı yok.'
                    : 'Trend çizgisi için en az 2 kilo kaydı gerekli (Son: ${formatDecimal(recentAsc.first.weightKg)} kg).',
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
            )
          else ...[
            SizedBox(
              height: 110,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineTouchData: const LineTouchData(enabled: false),
                  minY: _minY(recentAsc),
                  maxY: _maxY(recentAsc),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        for (int i = 0; i < recentAsc.length; i++)
                          FlSpot(i.toDouble(), recentAsc[i].weightKg),
                      ],
                      isCurved: true,
                      curveSmoothness: 0.3,
                      color: AppColors.positiveGreen,
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, barData) =>
                            spot.x == 0 || spot.x == recentAsc.length - 1,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(
                          radius: 4,
                          color: AppColors.positiveGreenLight,
                          strokeWidth: 1.5,
                          strokeColor: AppColors.obsidianBlack,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppColors.positiveGreen.withValues(alpha: 0.28),
                            AppColors.positiveGreen.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${formatShortDateTr(recentAsc.first.timestamp)} • ${formatDecimal(recentAsc.first.weightKg)} kg',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
                Text(
                  '${formatShortDateTr(recentAsc.last.timestamp)} • ${formatDecimal(recentAsc.last.weightKg)} kg',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.positiveGreenLight,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      ),
    );
  }

  double _minY(List<WeightLog> items) {
    final minVal = items.map((e) => e.weightKg).reduce((a, b) => a < b ? a : b);
    return minVal - 1.5;
  }

  double _maxY(List<WeightLog> items) {
    final maxVal = items.map((e) => e.weightKg).reduce((a, b) => a > b ? a : b);
    return maxVal + 1.5;
  }
}
