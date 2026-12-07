import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';

class WeightSummaryCard extends StatelessWidget {
  const WeightSummaryCard({
    super.key,
    required this.summary,
    this.onTap,
  });

  final WeightSummary summary;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final lostPositive = summary.totalLostKg >= 0;
    final pctText = (summary.progressFraction * 100).toStringAsFixed(0);
    final remainingText = summary.remainingToGoalKg <= 0
        ? 'Hedefe ulaşıldı'
        : 'Hedefe ${formatDecimal(summary.remainingToGoalKg)} kg';

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Kilo Durumu',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '%$pctText • $remainingText',
                style: AppTextStyles.numeric(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
              if (onTap != null) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: summary.totalLostKg.abs()),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (context, animatedLost, _) => Text(
              '${lostPositive ? '-' : '+'}${formatDecimal(animatedLost)} kg',
              style: AppTextStyles.numeric(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: lostPositive
                    ? AppColors.positiveGreen
                    : AppColors.warningAmber,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: summary.progressFraction),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (context, animatedProgress, _) => ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: animatedProgress,
                minHeight: 5,
                backgroundColor: AppColors.cardSurfaceElevated,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.positiveGreen,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _WeightColumn(
                label: 'Başlangıç',
                value: '${formatDecimal(summary.startingKg)} kg',
              ),
              _WeightColumn(
                label: 'Güncel',
                value: '${formatDecimal(summary.currentKg)} kg',
                highlight: true,
              ),
              _WeightColumn(
                label: 'Hedef',
                value: '${formatDecimal(summary.targetKg)} kg',
                alignEnd: true,
              ),
            ],
          ),
          if (summary.weeklyAvgRateKg != null) ...[
            const SizedBox(height: 14),
            const Divider(color: AppColors.cardBorder, height: 1),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'Haftalık hız: ${summary.weeklyAvgRateKg! <= 0 ? '-' : '+'}${formatDecimal(summary.weeklyAvgRateKg!.abs())} kg/hf',
                  style: AppTextStyles.numeric(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: summary.weeklyAvgRateKg! <= 0
                        ? AppColors.positiveGreen
                        : AppColors.warningAmber,
                  ),
                ),
                const Spacer(),
                if (summary.estimatedGoalDate != null)
                  Text(
                    'Tahmini: ${formatShortDateTr(summary.estimatedGoalDate!)}',
                    style: AppTextStyles.numeric(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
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
}

class _WeightColumn extends StatelessWidget {
  const _WeightColumn({
    required this.label,
    required this.value,
    this.highlight = false,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool highlight;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: alignEnd
            ? CrossAxisAlignment.end
            : (highlight ? CrossAxisAlignment.center : CrossAxisAlignment.start),
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: AppTextStyles.numeric(
              fontSize: 16,
              fontWeight: highlight ? FontWeight.w700 : FontWeight.w600,
              color: highlight ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
