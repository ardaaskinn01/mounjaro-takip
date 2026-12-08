import 'package:flutter/material.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/features/home/medication_level_detail_screen.dart';
import 'package:mounjaro/features/home/widgets/countdown_card.dart';
import 'package:mounjaro/features/home/widgets/medication_level_card.dart';
import 'package:mounjaro/features/home/widgets/mini_weight_chart_card.dart';
import 'package:mounjaro/features/home/widgets/weight_summary_card.dart';
import 'package:mounjaro/features/injections/widgets/injection_form_sheet.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.controller,
    this.onNavigateTab,
    this.onOpenDrawer,
    this.onOpenSettings,
    this.onOpenQuickBackfill,
    this.onOpenSupplements,
  });

  final AppDataController controller;
  final ValueChanged<int>? onNavigateTab;
  final VoidCallback? onOpenDrawer;
  final VoidCallback? onOpenSettings;
  final VoidCallback? onOpenQuickBackfill;
  final VoidCallback? onOpenSupplements;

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
    final countdown = HealthMetrics.computeCountdown(
      profile: profile,
      injectionsDesc: controller.injections,
    );

    return SafeArea(
      child: RefreshIndicator(
        color: AppColors.positiveGreen,
        onRefresh: controller.loadAll,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Menü',
                  onPressed: onOpenDrawer,
                  icon: const Icon(Icons.menu_rounded),
                ),
                const SizedBox(width: 4),
                const Expanded(
                  child: Text(
                    'Mounjaro',
                    style: TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Ayarlar',
                  onPressed: onOpenSettings,
                  icon: const Icon(Icons.settings_outlined),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (controller.pendingCelebration != null) ...[
              GlassCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ),
                borderColor: AppColors.positiveGreen.withValues(alpha: 0.4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Yeni başarı: ${controller.pendingCelebration!.title}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.positiveGreenLight,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: controller.dismissCelebration,
                      child: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],
            // Blok 1: Sonraki Enjeksiyon & Stok
            InjectionCountdownCard(
              profile: profile,
              injectionsDesc: controller.injections,
              onCardTap: () => onNavigateTab?.call(1),
              onLogInjectionTap: () => showInjectionFormSheet(
                context,
                controller: controller,
              ),
              onEditStockTap: onOpenSettings,
            ),
            const SizedBox(height: 14),
            // Blok 2: Kilo Durumu
            WeightSummaryCard(
              summary: weightSummary,
              onTap: () => onNavigateTab?.call(2),
            ),
            const SizedBox(height: 14),
            // Blok 3: Sade İlaç Düzeyi & Kilo Trendi
            MedicationLevelCard(
              injectionsDesc: controller.injections,
              nextDueDate: countdown.nextDueDate,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => MedicationLevelDetailScreen(
                      injectionsDesc: controller.injections,
                      nextDueDate: countdown.nextDueDate,
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            MiniWeightChartCard(
              weightsDesc: controller.weights,
              onSeeAllTap: () => onNavigateTab?.call(2),
            ),
            if (onOpenSupplements != null) ...[
              const SizedBox(height: 14),
              InkWell(
                onTap: onOpenSupplements,
                borderRadius: BorderRadius.circular(16),
                child: GlassCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.medication_outlined,
                        size: 20,
                        color: AppColors.accentPink,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          controller.supplements.isEmpty
                              ? 'Takviye Hatırlatıcıları (D Vitamini, Demir...)'
                              : 'Takviyeler: ${controller.supplements.where((s) => s.enabled).length} aktif hatırlatıcı',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
