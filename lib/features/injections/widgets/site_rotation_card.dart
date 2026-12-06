import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/injection_log.dart';

class SiteRotationCard extends StatelessWidget {
  const SiteRotationCard({
    super.key,
    required this.lastSite,
    required this.onSelectSite,
  });

  final InjectionSite? lastSite;
  final ValueChanged<InjectionSite> onSelectSite;

  @override
  Widget build(BuildContext context) {
    final recommended =
        lastSite?.nextRecommended() ?? InjectionSite.rightAbdomen;

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.rotate_right_rounded,
                size: 18,
                color: AppColors.positiveGreen,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Akıllı Bölge Rotasyonu',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.positiveGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Önerilen: ${recommended.label}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.positiveGreenLight,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            lastSite != null
                ? 'Son enjeksiyon: ${lastSite!.label}. Tahrişi önlemek için yeşil işaretli bölgeye dokunarak kayıt açabilirsin.'
                : 'Henüz enjeksiyon kaydı yok. Başlamak için bir bölge seç.',
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 2.8,
            children: InjectionSite.values.map((site) {
              final isLast = site == lastSite;
              final isRecommended = site == recommended;

              final Color borderColor = isRecommended
                  ? AppColors.positiveGreen
                  : isLast
                      ? AppColors.accentOrange.withValues(alpha: 0.65)
                      : AppColors.cardBorder;

              final Color bgColor = isRecommended
                  ? AppColors.positiveGreen.withValues(alpha: 0.14)
                  : isLast
                      ? AppColors.accentOrange.withValues(alpha: 0.12)
                      : Colors.white.withValues(alpha: 0.04);

              return InkWell(
                onTap: () => onSelectSite(site),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: borderColor,
                      width: isRecommended ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          site.label,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: isRecommended || isLast
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      if (isRecommended)
                        const _MiniTag(
                          text: 'Önerilen',
                          color: AppColors.positiveGreen,
                        )
                      else if (isLast)
                        const _MiniTag(
                          text: 'Son',
                          color: AppColors.accentOrangeSoft,
                        ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  const _MiniTag({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
