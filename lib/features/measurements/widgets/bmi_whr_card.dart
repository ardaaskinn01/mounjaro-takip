import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';

class BmiWhrCard extends StatelessWidget {
  const BmiWhrCard({
    super.key,
    required this.bmi,
    required this.whr,
  });

  final double? bmi;
  final double? whr;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Vücut Kitle İndeksi (VKİ)',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bmi != null ? formatDecimal(bmi!) : 'Boy girilmedi',
                  style: AppTextStyles.numeric(
                    fontSize: bmi != null ? 20 : 14,
                    fontWeight: FontWeight.w800,
                    color: bmi != null
                        ? AppColors.positiveGreenLight
                        : AppColors.textMuted,
                  ),
                ),
                if (bmi != null)
                  Text(
                    HealthMetrics.bmiCategoryTr(bmi!),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 44,
            color: AppColors.cardBorder,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bel / Basen Oranı',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  whr != null ? formatDecimal(whr!, decimals: 2) : 'Ölçüm yok',
                  style: AppTextStyles.numeric(
                    fontSize: whr != null ? 20 : 14,
                    fontWeight: FontWeight.w800,
                    color: whr != null
                        ? AppColors.positiveGreen
                        : AppColors.textMuted,
                  ),
                ),
                if (whr != null)
                  Text(
                    whr! <= 0.85 ? 'Dengeli oran' : 'Takip altında',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
