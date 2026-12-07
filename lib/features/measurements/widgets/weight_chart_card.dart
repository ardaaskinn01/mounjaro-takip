import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/weight_log.dart';

enum WeightTimeframe {
  oneMonth('1A', 30),
  threeMonths('3A', 90),
  sixMonths('6A', 180),
  all('Tümü', null);

  const WeightTimeframe(this.label, this.days);

  final String label;
  final int? days;
}

class WeightChartCard extends StatefulWidget {
  const WeightChartCard({
    super.key,
    required this.weightsDesc,
    required this.injectionsDesc,
    required this.targetWeightKg,
  });

  final List<WeightLog> weightsDesc;
  final List<InjectionLog> injectionsDesc;
  final double targetWeightKg;

  @override
  State<WeightChartCard> createState() => _WeightChartCardState();
}

class _WeightChartCardState extends State<WeightChartCard> {
  WeightTimeframe _timeframe = WeightTimeframe.all;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final cutoff = _timeframe.days == null
        ? null
        : now.subtract(Duration(days: _timeframe.days!));

    final filteredAsc = widget.weightsDesc
        .where((w) => cutoff == null || !w.timestamp.isBefore(cutoff))
        .toList()
        .reversed
        .toList();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Kilo Değişim Grafiği',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              ...WeightTimeframe.values.map((tf) {
                final selected = _timeframe == tf;
                return Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: InkWell(
                    onTap: () => setState(() => _timeframe = tf),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.accentGreen
                            : AppColors.cardSurfaceElevated,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        tf.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? AppColors.background
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 14),
          if (filteredAsc.length < 2)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  filteredAsc.isEmpty
                      ? 'Bu aralıkta kilo kaydı yok.'
                      : 'Grafik için en az 2 kilo kaydı gerekli.',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            )
          else
            _buildChart(filteredAsc),
          const SizedBox(height: 10),
          Row(
            children: [
              const _LegendItem(
                color: AppColors.positiveGreen,
                label: 'Kilo (kg)',
              ),
              const SizedBox(width: 14),
              _LegendItem(
                color: AppColors.textMuted,
                label: 'Hedef (${formatDecimal(widget.targetWeightKg)} kg)',
                dashed: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChart(List<WeightLog> itemsAsc) {
    final startDate = itemsAsc.first.timestamp;
    final endDate = itemsAsc.last.timestamp;
    final totalHours =
        endDate.difference(startDate).inHours.clamp(24, 999999).toDouble();

    double xFor(DateTime dt) =>
        dt.difference(startDate).inHours.toDouble().clamp(0, totalHours);

    final spots = itemsAsc
        .map((w) => FlSpot(xFor(w.timestamp), w.weightKg))
        .toList();

    final minWeight = itemsAsc
        .map((e) => e.weightKg)
        .fold<double>(widget.targetWeightKg, (a, b) => a < b ? a : b);
    final maxWeight = itemsAsc
        .map((e) => e.weightKg)
        .fold<double>(widget.targetWeightKg, (a, b) => a > b ? a : b);

    final rawSpan = (maxWeight - minWeight).abs();
    final double yStep = rawSpan <= 6
        ? 1.0
        : (rawSpan <= 14 ? 2.0 : (rawSpan <= 35 ? 5.0 : 10.0));
    final minY = ((minWeight - yStep) / yStep).floor() * yStep;
    final maxY = ((maxWeight + yStep) / yStep).ceil() * yStep;
    final double xInterval = (totalHours / 2).clamp(24.0, 999999.0);

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: totalHours,
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: yStep,
            getDrawingHorizontalLine: (v) => FlLine(
              color: Colors.white.withValues(alpha: 0.05),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: widget.targetWeightKg,
                color: AppColors.textMuted,
                strokeWidth: 1.2,
                dashArray: [6, 4],
              ),
            ],
          ),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 38,
                interval: yStep,
                getTitlesWidget: (val, meta) {
                  if (val == meta.min || val == meta.max) {
                    return const SizedBox.shrink();
                  }
                  return Text(
                    val.toInt().toString(),
                    style: AppTextStyles.numeric(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval: xInterval,
                getTitlesWidget: (val, meta) {
                  // Son etikete çok yakın ara etiketleri çakışmayı önlemek için gizle.
                  if (val > 0 &&
                      val < totalHours &&
                      (totalHours - val) < xInterval * 0.45) {
                    return const SizedBox.shrink();
                  }
                  final dt = startDate.add(Duration(hours: val.round()));
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${dt.day}.${dt.month}',
                      style: AppTextStyles.numeric(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textMuted,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => AppColors.espressoBlack,
              tooltipBorder: const BorderSide(color: AppColors.cardBorder),
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((spot) {
                  final item = itemsAsc[spot.spotIndex];
                  final dose = HealthMetrics.findDoseAtDate(
                    date: item.timestamp,
                    injectionsDesc: widget.injectionsDesc,
                  );
                  final doseLine =
                      dose != null ? '\nDoz: ${formatDoseMg(dose)}' : '';
                  return LineTooltipItem(
                    '${formatShortDateTr(item.timestamp)}\n${formatDecimal(item.weightKg)} kg$doseLine',
                    const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.positiveGreenLight,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              curveSmoothness: 0.28,
              color: AppColors.positiveGreen,
              barWidth: 3,
              dotData: FlDotData(
                show: itemsAsc.length <= 25,
                getDotPainter: (spot, percent, bar, idx) => FlDotCirclePainter(
                  radius: 3.5,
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
                    AppColors.positiveGreen.withValues(alpha: 0.25),
                    AppColors.positiveGreen.withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.label,
    this.dashed = false,
  });

  final Color color;
  final String label;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: dashed ? 2 : 3,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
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
