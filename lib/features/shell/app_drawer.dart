import 'package:flutter/material.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.controller,
    required this.onOpenSettings,
    required this.onOpenQuickBackfill,
    this.onOpenSupplements,
  });

  final AppDataController controller;
  final VoidCallback onOpenSettings;
  final VoidCallback onOpenQuickBackfill;
  final VoidCallback? onOpenSupplements;

  @override
  Widget build(BuildContext context) {
    final profile = controller.profile;
    return Drawer(
      backgroundColor: AppColors.espressoBlack,
      child: Container(
        decoration: const BoxDecoration(
          gradient: AppGradients.mainBackground,
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.asset(
                        'assets/logo2.jpg',
                        width: 52,
                        height: 52,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mounjaro Takip',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (profile != null)
                            Text(
                              'Mevcut Doz: ${formatDoseMg(profile.currentDoseMg)}',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.positiveGreenLight,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(color: AppColors.cardBorder, height: 1),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(
                  Icons.tune_rounded,
                  color: AppColors.accentOrangeSoft,
                ),
                title: const Text('Profil ve Ayarlar'),
                subtitle: const Text(
                  'Başlangıç, hedef kilo ve hatırlatıcılar',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  onOpenSettings();
                },
              ),
              ListTile(
                leading: const Icon(
                  Icons.history_edu_rounded,
                  color: AppColors.accentPink,
                ),
                title: const Text('Geçmişten Hızlı Giriş'),
                subtitle: const Text(
                  'Geçmişe ait verilerini seri şekilde ekle',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  onOpenQuickBackfill();
                },
              ),
              if (onOpenSupplements != null)
                ListTile(
                  leading: const Icon(
                    Icons.medication_outlined,
                    color: AppColors.accentPinkSoft,
                  ),
                  title: const Text('Takviye Hatırlatıcıları'),
                  subtitle: const Text(
                    'D Vitamini, Demir, B12 vb. rutinler',
                    style:
                        TextStyle(fontSize: 12, color: AppColors.textSecondary),
                  ),
                  onTap: () {
                    Navigator.of(context).pop();
                    onOpenSupplements!();
                  },
                ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Toplam ${controller.injections.length} enjeksiyon • ${controller.weights.length} kilo • ${controller.measurements.length} ölçü kaydı',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
