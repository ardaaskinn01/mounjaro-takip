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

  void _openSitePicker(BuildContext context, InjectionSite recommended) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Text(
                'Enjeksiyon Bölgesi Seç',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            ...InjectionSite.values.map((site) {
              final isRecommended = site == recommended;
              final isLast = site == lastSite;
              return ListTile(
                title: Text(
                  site.label,
                  style: TextStyle(
                    fontWeight:
                        isRecommended ? FontWeight.w700 : FontWeight.w500,
                    color: isRecommended
                        ? AppColors.positiveGreen
                        : AppColors.textPrimary,
                  ),
                ),
                trailing: isRecommended
                    ? const Text(
                        'Önerilen',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.positiveGreen,
                        ),
                      )
                    : (isLast
                        ? const Text(
                            'Son kullanılan',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textMuted,
                            ),
                          )
                        : null),
                onTap: () {
                  Navigator.of(ctx).pop();
                  onSelectSite(site);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recommended =
        lastSite?.nextRecommended() ?? InjectionSite.rightAbdomen;

    return InkWell(
      onTap: () => _openSitePicker(context, recommended),
      borderRadius: BorderRadius.circular(16),
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Önerilen Bölge',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    recommended.label,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.positiveGreen,
                    ),
                  ),
                ],
              ),
            ),
            if (lastSite != null)
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: Text(
                  'Son: ${lastSite!.label}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            const Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: AppColors.textMuted,
            ),
          ],
        ),
      ),
    );
  }
}
