import 'package:flutter/material.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/empty_state_card.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/weight_log.dart';
import 'package:mounjaro/features/measurements/widgets/measurement_form_sheet.dart';
import 'package:mounjaro/features/measurements/widgets/measurements_chart_card.dart';
import 'package:mounjaro/features/measurements/widgets/weight_chart_card.dart';
import 'package:mounjaro/features/measurements/widgets/weight_form_sheet.dart';

enum _HistoryTab { weights, measurements }

class MeasurementsScreen extends StatefulWidget {
  const MeasurementsScreen({
    super.key,
    required this.controller,
    this.onOpenQuickBackfill,
  });

  final AppDataController controller;
  final VoidCallback? onOpenQuickBackfill;

  @override
  State<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends State<MeasurementsScreen> {
  _HistoryTab _historyTab = _HistoryTab.weights;

  Future<bool> _confirmDelete(BuildContext context, String label) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.espressoBlack,
        title: const Text('Kaydı Sil'),
        content: Text('$label kaydını kalıcı olarak silmek istediğine emin misin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.dangerCoral),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.controller.profile;
    final weights = widget.controller.weights;
    final measurements = widget.controller.measurements;
    final bmi = HealthMetrics.computeBmi(
      weightKg: widget.controller.currentWeightKg,
      heightCm: profile?.heightCm,
    );
    final whr = HealthMetrics.computeLatestWaistHipRatio(measurements);

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Kilo ve Ölçü Takibi',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (widget.onOpenQuickBackfill != null)
                TextButton.icon(
                  onPressed: widget.onOpenQuickBackfill,
                  icon: const Icon(
                    Icons.history_edu_rounded,
                    size: 18,
                    color: AppColors.positiveGreenLight,
                  ),
                  label: const Text(
                    'Hızlı Geçmiş',
                    style: TextStyle(color: AppColors.positiveGreenLight),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => showWeightFormSheet(
                    context,
                    controller: widget.controller,
                  ),
                  icon: const Icon(Icons.monitor_weight_rounded, size: 18),
                  label: const Text('Kilo Ekle'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showMeasurementFormSheet(
                    context,
                    controller: widget.controller,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.positiveGreenLight,
                    side: BorderSide(
                      color: AppColors.positiveGreen.withValues(alpha: 0.45),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.straighten_rounded, size: 18),
                  label: const Text('Bel & Basen Ekle'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          WeightChartCard(
            weightsDesc: weights,
            injectionsDesc: widget.controller.injections,
            targetWeightKg: profile?.targetWeightKg ?? 70,
          ),
          const SizedBox(height: 14),
          MeasurementsChartCard(
            measurementsDesc: measurements,
            bmi: bmi,
            whr: whr,
          ),
          const SizedBox(height: 20),
          const Text(
            'Kayıt Geçmişi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          SegmentedButton<_HistoryTab>(
            selected: {_historyTab},
            onSelectionChanged: (s) => setState(() => _historyTab = s.first),
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.accentPink;
                }
                return AppColors.cardSurface;
              }),
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return Colors.white;
                }
                return AppColors.textSecondary;
              }),
            ),
            segments: [
              ButtonSegment(
                value: _HistoryTab.weights,
                label: Text('Kilo (${weights.length})'),
              ),
              ButtonSegment(
                value: _HistoryTab.measurements,
                label: Text('Bel & Basen (${measurements.length})'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_historyTab == _HistoryTab.weights)
            _buildWeightList(weights)
          else
            _buildMeasurementList(measurements),
        ],
      ),
    );
  }

  Widget _buildWeightList(List<WeightLog> weights) {
    if (weights.isEmpty) {
      return EmptyStateCard(
        icon: Icons.monitor_weight_outlined,
        title: 'Henüz kilo kaydı yok',
        subtitle:
            'Kilo değişim grafiğini görmek için güncel veya geçmiş kilolarını ekleyebilirsin.',
        primaryActionLabel: 'Kilo Ekle',
        onPrimaryAction: () => showWeightFormSheet(
          context,
          controller: widget.controller,
        ),
        secondaryActionLabel:
            widget.onOpenQuickBackfill != null ? 'Hızlı Geçmiş' : null,
        onSecondaryAction: widget.onOpenQuickBackfill,
      );
    }

    final groups = _groupByMonth(weights, (w) => w.timestamp);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int g = 0; g < groups.length; g++) ...[
          _buildWeightMonthHeader(groups, g),
          for (int i = 0; i < groups[g].items.length; i++) ...[
            () {
              final item = groups[g].items[i];
              // Bir önceki kronolojik kaydı bul (aynı ayda sonraki veya önceki ayın ilk kaydı).
              WeightLog? previous;
              if (i + 1 < groups[g].items.length) {
                previous = groups[g].items[i + 1];
              } else if (g + 1 < groups.length) {
                previous = groups[g + 1].items.first;
              }
              return _buildWeightTile(item: item, previous: previous);
            }(),
          ],
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _buildWeightMonthHeader(
    List<_MonthGroup<WeightLog>> groups,
    int groupIndex,
  ) {
    final group = groups[groupIndex];
    final latestInMonth = group.items.first.weightKg;
    double? baseline;
    if (groupIndex + 1 < groups.length) {
      baseline = groups[groupIndex + 1].items.first.weightKg;
    } else if (group.items.length >= 2) {
      baseline = group.items.last.weightKg;
    }
    final double? monthDelta =
        baseline != null ? (latestInMonth - baseline) : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Row(
        children: [
          Text(
            group.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          if (monthDelta != null) _DeltaPill(delta: monthDelta, unit: 'kg'),
        ],
      ),
    );
  }

  Widget _buildWeightTile({
    required WeightLog item,
    required WeightLog? previous,
  }) {
    final delta = previous != null ? item.weightKg - previous.weightKg : null;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey('w_${item.id}'),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppColors.dangerCoral.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.dangerCoral,
          ),
        ),
        confirmDismiss: (_) => _confirmDelete(
          context,
          '${formatDecimal(item.weightKg)} kg (${formatShortDateTr(item.timestamp)})',
        ),
        onDismissed: (_) {
          if (item.id != null) widget.controller.deleteWeight(item.id!);
        },
        child: InkWell(
          onTap: () => showWeightFormSheet(
            context,
            controller: widget.controller,
            initial: item,
          ),
          borderRadius: BorderRadius.circular(20),
          child: GlassCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${formatDecimal(item.weightKg)} kg',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatDateTimeTr(item.timestamp),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (item.note != null && item.note!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          item.note!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (delta != null) _DeltaPill(delta: delta, unit: 'kg'),
                IconButton(
                  tooltip: 'Sil',
                  onPressed: () async {
                    if (item.id == null) return;
                    final ok = await _confirmDelete(
                      context,
                      '${formatDecimal(item.weightKg)} kg (${formatShortDateTr(item.timestamp)})',
                    );
                    if (ok) await widget.controller.deleteWeight(item.id!);
                  },
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMeasurementList(List<BodyMeasurementLog> items) {
    if (items.isEmpty) {
      return EmptyStateCard(
        icon: Icons.straighten_rounded,
        title: 'Henüz bel veya basen ölçüsü yok',
        subtitle:
            'Santimetre bazında incelmeni ve bel/basen oranını takip etmek için ilk ölçünü ekle.',
        primaryActionLabel: 'Bel & Basen Ekle',
        onPrimaryAction: () => showMeasurementFormSheet(
          context,
          controller: widget.controller,
        ),
        secondaryActionLabel:
            widget.onOpenQuickBackfill != null ? 'Hızlı Geçmiş' : null,
        onSecondaryAction: widget.onOpenQuickBackfill,
      );
    }

    final groups = _groupByMonth(items, (m) => m.timestamp);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int g = 0; g < groups.length; g++) ...[
          _buildMeasurementMonthHeader(groups, g),
          for (int i = 0; i < groups[g].items.length; i++) ...[
            () {
              final item = groups[g].items[i];
              BodyMeasurementLog? previous;
              if (i + 1 < groups[g].items.length) {
                previous = groups[g].items[i + 1];
              } else if (g + 1 < groups.length) {
                previous = groups[g + 1].items.first;
              }
              return _buildMeasurementTile(item: item, previous: previous);
            }(),
          ],
          const SizedBox(height: 6),
        ],
      ],
    );
  }

  Widget _buildMeasurementMonthHeader(
    List<_MonthGroup<BodyMeasurementLog>> groups,
    int groupIndex,
  ) {
    final group = groups[groupIndex];
    final latestWaist = group.items
        .where((m) => m.waistCm != null)
        .map((m) => m.waistCm!)
        .firstOrNull;
    double? baselineWaist;
    if (groupIndex + 1 < groups.length) {
      baselineWaist = groups[groupIndex + 1]
          .items
          .where((m) => m.waistCm != null)
          .map((m) => m.waistCm!)
          .firstOrNull;
    } else {
      final waists = group.items
          .where((m) => m.waistCm != null)
          .map((m) => m.waistCm!)
          .toList();
      if (waists.length >= 2) baselineWaist = waists.last;
    }
    final double? waistDelta = (latestWaist != null && baselineWaist != null)
        ? (latestWaist - baselineWaist)
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      child: Row(
        children: [
          Text(
            group.title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const Spacer(),
          if (waistDelta != null)
            _DeltaPill(delta: waistDelta, unit: 'cm (bel)'),
        ],
      ),
    );
  }

  List<_MonthGroup<T>> _groupByMonth<T>(
    List<T> items,
    DateTime Function(T) dateOf,
  ) {
    final groups = <_MonthGroup<T>>[];
    for (final item in items) {
      final dt = dateOf(item);
      final title = formatMonthYearTr(dt);
      if (groups.isEmpty ||
          groups.last.year != dt.year ||
          groups.last.month != dt.month) {
        groups.add(
          _MonthGroup<T>(
            year: dt.year,
            month: dt.month,
            title: title,
            items: [item],
          ),
        );
      } else {
        groups.last.items.add(item);
      }
    }
    return groups;
  }

  Widget _buildMeasurementTile({
    required BodyMeasurementLog item,
    required BodyMeasurementLog? previous,
  }) {
    final parts = <String>[];
    if (item.waistCm != null) parts.add('Bel: ${formatDecimal(item.waistCm!)} cm');
    if (item.hipCm != null) parts.add('Basen: ${formatDecimal(item.hipCm!)} cm');

    final double? waistDelta = (item.waistCm != null && previous?.waistCm != null)
        ? item.waistCm! - previous!.waistCm!
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Dismissible(
        key: ValueKey('m_${item.id}'),
        direction: DismissDirection.endToStart,
        background: Container(
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          decoration: BoxDecoration(
            color: AppColors.dangerCoral.withValues(alpha: 0.25),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(
            Icons.delete_outline_rounded,
            color: AppColors.dangerCoral,
          ),
        ),
        confirmDismiss: (_) => _confirmDelete(
          context,
          'Ölçü (${formatShortDateTr(item.timestamp)})',
        ),
        onDismissed: (_) {
          if (item.id != null) widget.controller.deleteMeasurement(item.id!);
        },
        child: InkWell(
          onTap: () => showMeasurementFormSheet(
            context,
            controller: widget.controller,
            initial: item,
          ),
          borderRadius: BorderRadius.circular(20),
          child: GlassCard(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        parts.join('  •  '),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        formatDateTr(item.timestamp),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (item.note != null && item.note!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          item.note!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (waistDelta != null)
                  _DeltaPill(delta: waistDelta, unit: 'cm'),
                IconButton(
                  tooltip: 'Sil',
                  onPressed: () async {
                    if (item.id == null) return;
                    final ok = await _confirmDelete(
                      context,
                      'Ölçü (${formatShortDateTr(item.timestamp)})',
                    );
                    if (ok) await widget.controller.deleteMeasurement(item.id!);
                  },
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MonthGroup<T> {
  const _MonthGroup({
    required this.year,
    required this.month,
    required this.title,
    required this.items,
  });

  final int year;
  final int month;
  final String title;
  final List<T> items;
}

class _DeltaPill extends StatelessWidget {
  const _DeltaPill({required this.delta, required this.unit});

  final double delta;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final isLoss = delta <= 0;
    final color = isLoss ? AppColors.positiveGreenLight : AppColors.warningAmber;
    final sign = delta > 0 ? '+' : (delta < 0 ? '-' : '');
    return Text(
      '$sign${formatDecimal(delta.abs())} $unit',
      style: AppTextStyles.numeric(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }
}
