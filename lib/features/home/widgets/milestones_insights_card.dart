import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/injection_log.dart';

class MilestonesInsightsCard extends StatelessWidget {
  const MilestonesInsightsCard({
    super.key,
    required this.badges,
    required this.weightSummary,
    required this.latestInjection,
    this.waistLostCm,
  });

  final List<MilestoneBadge> badges;
  final WeightSummary weightSummary;
  final InjectionLog? latestInjection;
  final double? waistLostCm;

  @override
  Widget build(BuildContext context) {
    final unlockedCount = badges.where((b) => b.unlocked).length;
    final nextSite = latestInjection?.site.nextRecommended();

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                size: 18,
                color: AppColors.positiveGreen,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Başarı Rozetleri & İçgörüler',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Text(
                '$unlockedCount/${badges.length}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.positiveGreenLight,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (weightSummary.last7DaysDeltaKg != null) ...[
            _InsightRow(
              icon: Icons.auto_graph_rounded,
              color: weightSummary.last7DaysDeltaKg! <= 0
                  ? AppColors.positiveGreen
                  : AppColors.warningAmber,
              text: weightSummary.last7DaysDeltaKg! <= 0
                  ? 'Son dönemde ${formatDecimal(weightSummary.last7DaysDeltaKg!.abs())} kg değişim (düşüş) yakaladın.'
                  : 'Son dönemde +${formatDecimal(weightSummary.last7DaysDeltaKg!)} kg dalgalanma görünüyor.',
            ),
            const SizedBox(height: 8),
          ],
          if (waistLostCm != null && waistLostCm! > 0) ...[
            _InsightRow(
              icon: Icons.straighten_rounded,
              color: AppColors.positiveGreenLight,
              text:
                  'Toplam bel incelmen: ${formatDecimal(waistLostCm!)} cm!',
            ),
            const SizedBox(height: 8),
          ],
          if (nextSite != null) ...[
            _InsightRow(
              icon: Icons.rotate_right_rounded,
              color: AppColors.accentOrangeSoft,
              text: 'Sıradaki önerilen bölge: ${nextSite.label}',
            ),
            const SizedBox(height: 12),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: badges.map((badge) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(
                  color: badge.unlocked
                      ? AppColors.positiveGreen.withValues(alpha: 0.16)
                      : Colors.white.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: badge.unlocked
                        ? AppColors.positiveGreen.withValues(alpha: 0.45)
                        : AppColors.cardBorder,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      badge.unlocked
                          ? Icons.verified_rounded
                          : Icons.lock_outline_rounded,
                      size: 15,
                      color: badge.unlocked
                          ? AppColors.positiveGreen
                          : AppColors.textMuted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      badge.title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: badge.unlocked
                            ? AppColors.positiveGreenLight
                            : AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
