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

    final transitions = HealthMetrics.findDoseTransitions(widget.injectionsDesc);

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
                            ? AppColors.accentOrange
                            : Colors.white.withValues(alpha: 0.06),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        tf.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: selected
                              ? Colors.white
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
            _buildChart(filteredAsc, transitions),
          const SizedBox(height: 10),
          Row(
            children: [
              _LegendItem(
                color: AppColors.positiveGreen,
                label: 'Kilo (kg)',
              ),
              const SizedBox(width: 14),
              _LegendItem(
                color: Colors.white54,
                label: 'Hedef (${formatDecimal(widget.targetWeightKg)} kg)',
                dashed: true,
              ),
              const SizedBox(width: 14),
              const _LegendItem(
                color: AppColors.accentOrangeSoft,
                label: 'Doz Geçişi',
                dashed: true,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildChart(
    List<WeightLog> itemsAsc,
    List<InjectionLog> transitions,
  ) {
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

    final minY = (minWeight - 2.0).floorToDouble();
    final maxY = (maxWeight + 2.0).ceilToDouble();

    final visibleTransitions = transitions
        .where(
          (t) =>
              !t.timestamp.isBefore(startDate) &&
              !t.timestamp.isAfter(endDate),
        )
        .toList();

    return SizedBox(
      height: 210,
      child: LineChart(
        LineChartData(
          minX: 0,
          maxX: totalHours,
          minY: minY,
          maxY: maxY,
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (v) => FlLine(
              color: Colors.white.withValues(alpha: 0.06),
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          extraLinesData: ExtraLinesData(
            horizontalLines: [
              HorizontalLine(
                y: widget.targetWeightKg,
                color: Colors.white54,
                strokeWidth: 1.2,
                dashArray: [6, 4],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topRight,
                  style: const TextStyle(
                    fontSize: 10,
                    color: Colors.white70,
                    fontWeight: FontWeight.w600,
                  ),
                  labelResolver: (_) =>
                      'Hedef ${formatDecimal(widget.targetWeightKg)}',
                ),
              ),
            ],
            verticalLines: visibleTransitions.map((t) {
              return VerticalLine(
                x: xFor(t.timestamp),
                color: AppColors.accentOrangeSoft.withValues(alpha: 0.65),
                strokeWidth: 1.2,
                dashArray: [4, 4],
                label: VerticalLineLabel(
                  show: true,
                  alignment: Alignment.topCenter,
                  padding: const EdgeInsets.only(bottom: 4),
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: AppColors.accentOrangeSoft,
                  ),
                  labelResolver: (_) => formatDoseMg(t.doseMg),
                ),
              );
            }).toList(),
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
                getTitlesWidget: (val, meta) => Text(
                  val.toInt().toString(),
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 22,
                interval: totalHours / 3,
                getTitlesWidget: (val, meta) {
                  final dt = startDate.add(Duration(hours: val.round()));
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      '${dt.day}.${dt.month}',
                      style: const TextStyle(
                        fontSize: 10,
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
