import 'package:flutter/material.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/features/home/widgets/countdown_card.dart';
import 'package:mounjaro/features/home/widgets/medication_level_card.dart';
import 'package:mounjaro/features/home/widgets/milestones_insights_card.dart';
import 'package:mounjaro/features/home/widgets/mini_weight_chart_card.dart';
import 'package:mounjaro/features/home/widgets/weight_summary_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    this.onNavigateTab,
    this.onOpenDrawer,
    this.onOpenSettings,
    this.onOpenQuickBackfill,
  });

  final AppDataController controller;
  final ValueChanged<int>? onNavigateTab;
  final VoidCallback? onOpenDrawer;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onOpenQuickBackfill;

  @override
  Widget build(BuildContext context) {
    final profile = controller.profile;
    if (profile == null) {
      return const SizedBox.shrink();
    }

    final weightSummary = HealthMetrics.computeWeightSummary(
      profile: profile,
      weightsDesc: controller.weights,
    );
    final waistLost =
        HealthMetrics.computeTotalWaistLostCm(controller.measurements);
    final badges = HealthMetrics.computeMilestones(
      weightSummary: weightSummary,
      injections: controller.injections,
      measurementsDesc: controller.measurements,
    );

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.accentOrange,
        onRefresh: controller.loadAll,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Menü',
                  onPressed: onOpenDrawer,
                  icon: const Icon(Icons.menu_rounded),
                ),
                const SizedBox(width: 4),
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.asset(
                    'assets/logo2.jpg',
                    width: 40,
                    height: 40,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mounjaro Takip',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        formatFullDateWithDayTr(DateTime.now()),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Geçmişten Hızlı Giriş',
                  onPressed: onOpenQuickBackfill,
                  icon: const Icon(
                    Icons.history_edu_rounded,
                    color: AppColors.positiveGreenLight,
                  ),
                ),
                IconButton(
                  tooltip: 'Profil ve Ayarlar',
                  onPressed: onOpenSettings,
                  icon: const Icon(Icons.settings_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AnimatedSize(
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              child: controller.pendingCelebration != null
                  ? Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: GlassCard(
                        gradient: AppGradients.positiveHighlight,
                        borderColor: AppColors.positiveGreen,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.celebration_rounded,
                              color: AppColors.positiveGreen,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Yeni Başarı: ${controller.pendingCelebration!.title}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.positiveGreenLight,
                                    ),
                                  ),
                                  Text(
                                    controller.pendingCelebration!.subtitle,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: controller.dismissCelebration,
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
            InjectionCountdownCard(
              profile: profile,
              injectionsDesc: controller.injections,
              onLogInjectionTap: () => onNavigateTab?.call(1),
            ),
            const SizedBox(height: 14),
            WeightSummaryCard(summary: weightSummary),
            const SizedBox(height: 14),
            MiniWeightChartCard(
              weightsDesc: controller.weights,
              onSeeAllTap: () => onNavigateTab?.call(2),
            ),
            const SizedBox(height: 14),
            MedicationLevelCard(injectionsDesc: controller.injections),
            const SizedBox(height: 14),
            MilestonesInsightsCard(
              badges: badges,
              weightSummary: weightSummary,
              latestInjection: controller.latestInjection,
              waistLostCm: waistLost,
            ),
          ],
        ),
      ),
    );
  }
}
