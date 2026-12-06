import 'package:flutter/material.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/empty_state_card.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/weight_log.dart';
import 'package:mounjaro/features/measurements/widgets/bmi_whr_card.dart';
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
          BmiWhrCard(bmi: bmi, whr: whr),
          const SizedBox(height: 14),
          MeasurementsChartCard(measurementsDesc: measurements),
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
                  return AppColors.accentOrange;
                }
                return AppColors.cardSurface;
              }),
              foregroundColor: WidgetStateProperty.all(Colors.white),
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

    return Column(
      children: [
        for (int i = 0; i < weights.length; i++)
          _buildWeightTile(
            item: weights[i],
            previous: i + 1 < weights.length ? weights[i + 1] : null,
          ),
      ],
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

    return Column(
      children: [
        for (int i = 0; i < items.length; i++)
          _buildMeasurementTile(
            item: items[i],
            previous: i + 1 < items.length ? items[i + 1] : null,
          ),
      ],
    );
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

class _DeltaPill extends StatelessWidget {
  const _DeltaPill({required this.delta, required this.unit});

  final double delta;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final isLoss = delta <= 0;
    final color = isLoss ? AppColors.positiveGreenLight : AppColors.warningAmber;
    final sign = delta > 0 ? '+' : (delta < 0 ? '-' : '');
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '$sign${formatDecimal(delta.abs())} $unit',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
