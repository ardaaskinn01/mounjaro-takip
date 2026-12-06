import 'package:flutter/material.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';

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
    final currentWeight = controller.currentWeightKg;
    final totalLost = (profile != null && currentWeight != null)
        ? (profile.startingWeightKg - currentWeight)
        : 0.0;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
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
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mounjaro Takip',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Kişisel yolculuğun',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Profil ve Ayarlar',
                onPressed: onOpenSettings,
                icon: const Icon(Icons.settings_rounded),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GlassCard(
            gradient: AppGradients.heroCard,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Profil Özeti',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                if (profile != null) ...[
                  Text(
                    'Başlangıç: ${formatDecimal(profile.startingWeightKg)} kg  •  Hedef: ${formatDecimal(profile.targetWeightKg)} kg',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Toplam Verilen: ${formatDecimal(totalLost)} kg',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: AppColors.positiveGreenLight,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: onOpenQuickBackfill,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white38),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.history_edu_rounded, size: 18),
                  label: const Text('8 Aylık Geçmiş Notları Hızlı Ekle'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
