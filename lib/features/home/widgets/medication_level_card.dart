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
    this.nextDueDate,
    this.onTap,
  });

  final List<InjectionLog> injectionsDesc;
  final DateTime? nextDueDate;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final activeNowMg = HealthMetrics.estimateActiveMgAt(
      injections: injectionsDesc,
      at: now,
    );
    final activeIn24hMg = HealthMetrics.estimateActiveMgAt(
      injections: injectionsDesc,
      at: now.add(const Duration(hours: 24)),
    );
    final nextCheckTime =
        (nextDueDate != null && nextDueDate!.isAfter(now))
            ? nextDueDate!
            : now.add(const Duration(days: 7));
    final activeAtNextDoseMg = HealthMetrics.estimateActiveMgAt(
      injections: injectionsDesc,
      at: nextCheckTime,
    );

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Tahmini İlaç Düzeyi',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                if (onTap != null)
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 16,
                    color: AppColors.textMuted,
                  ),
              ],
            ),
          const SizedBox(height: 12),
          if (injectionsDesc.isEmpty)
            const Text(
              'Henüz enjeksiyon kaydı yok.',
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            )
          else
            Row(
              children: [
                _NumericLevelCol(
                  label: 'Şu an',
                  value: '~${formatDecimal(activeNowMg)} mg',
                  highlight: true,
                ),
                _NumericLevelCol(
                  label: '24 saat sonra',
                  value: '~${formatDecimal(activeIn24hMg)} mg',
                  alignCenter: true,
                ),
                _NumericLevelCol(
                  label: 'Sonraki dozda',
                  value: '~${formatDecimal(activeAtNextDoseMg)} mg',
                  alignEnd: true,
                ),
              ],
            ),
          const SizedBox(height: 10),
          const Text(
            'Bilgilendirme amaçlıdır, tıbbi tavsiye değildir.',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
      ),
    );
  }
}

class _NumericLevelCol extends StatelessWidget {
  const _NumericLevelCol({
    required this.label,
    required this.value,
    this.highlight = false,
    this.alignCenter = false,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool highlight;
  final bool alignCenter;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: alignEnd
            ? CrossAxisAlignment.end
            : (alignCenter
                ? CrossAxisAlignment.center
                : CrossAxisAlignment.start),
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTextStyles.numeric(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: highlight
                  ? AppColors.positiveGreen
                  : AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
