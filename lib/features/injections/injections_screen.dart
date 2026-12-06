import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';

class InjectionsScreen extends StatelessWidget {
  const InjectionsScreen({super.key, this.onOpenQuickBackfill});

  final VoidCallback? onOpenQuickBackfill;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Enjeksiyon Takibi',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (onOpenQuickBackfill != null)
                TextButton.icon(
                  onPressed: onOpenQuickBackfill,
                  icon: const Icon(
                    Icons.history_edu_rounded,
                    size: 18,
                    color: AppColors.positiveGreenLight,
                  ),
                  label: const Text(
                    'Hızlı Geçmiş',
                    style: TextStyle(color: AppColors.positiveGreenLight),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          const GlassCard(
            child: Text(
              'Doz seçimi, enjeksiyon bölgesi rotasyonu, geçmiş tarihli kayıt ve yan etki takibi burada yer alacak.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
