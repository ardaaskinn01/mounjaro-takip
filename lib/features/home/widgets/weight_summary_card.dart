import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';

class WeightSummaryCard extends StatelessWidget {
  const WeightSummaryCard({
    super.key,
    required this.summary,
  });

  final WeightSummary summary;

  @override
  Widget build(BuildContext context) {
    final lostPositive = summary.totalLostKg >= 0;
    final pctText = (summary.progressFraction * 100).toStringAsFixed(0);
    final remainingText = summary.remainingToGoalKg <= 0
        ? 'Hedefe ulaşıldı!'
        : 'Hedefe ${formatDecimal(summary.remainingToGoalKg)} kg kaldı';

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Kilo Özeti',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.positiveGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.positiveGreen.withValues(alpha: 0.35),
                  ),
                ),
                child: Text(
                  '%$pctText Tamamlandı',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.positiveGreenLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: lostPositive ? AppGradients.positiveHighlight : null,
              color: lostPositive ? null : Colors.white.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: lostPositive
                    ? AppColors.positiveGreen.withValues(alpha: 0.3)
                    : AppColors.cardBorder,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  lostPositive
                      ? Icons.trending_down_rounded
                      : Icons.trending_up_rounded,
                  color: lostPositive
                      ? AppColors.positiveGreen
                      : AppColors.warningAmber,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Toplam Verilen Kilo',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        '${lostPositive ? '-' : '+'}${formatDecimal(summary.totalLostKg.abs())} kg',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: lostPositive
                              ? AppColors.positiveGreenLight
                              : AppColors.warningAmber,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  remainingText,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: summary.progressFraction,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.positiveGreen,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _StatPill(
                label: 'Başlangıç',
                value: '${formatDecimal(summary.startingKg)} kg',
              ),
              const SizedBox(width: 8),
              _StatPill(
                label: 'Güncel',
                value: '${formatDecimal(summary.currentKg)} kg',
                highlight: true,
              ),
              const SizedBox(width: 8),
              _StatPill(
                label: 'Hedef',
                value: '${formatDecimal(summary.targetKg)} kg',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: highlight
              ? AppColors.accentOrange.withValues(alpha: 0.16)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: highlight
                ? AppColors.accentOrange.withValues(alpha: 0.4)
                : AppColors.cardBorder,
          ),
        ),
        child: Column(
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
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
