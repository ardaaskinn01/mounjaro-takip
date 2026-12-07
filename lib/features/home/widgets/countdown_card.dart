import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/utils/health_metrics.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/user_profile.dart';

class InjectionCountdownCard extends StatefulWidget {
  const InjectionCountdownCard({
    super.key,
    required this.profile,
    required this.injectionsDesc,
    required this.onLogInjectionTap,
    this.onCardTap,
    this.onEditStockTap,
  });

  final UserProfile profile;
  final List<InjectionLog> injectionsDesc;
  final VoidCallback onLogInjectionTap;
  final VoidCallback? onCardTap;
  final VoidCallback? onEditStockTap;

  @override
  State<InjectionCountdownCard> createState() => _InjectionCountdownCardState();
}

class _InjectionCountdownCardState extends State<InjectionCountdownCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final info = HealthMetrics.computeCountdown(
      profile: widget.profile,
      injectionsDesc: widget.injectionsDesc,
    );

    final absDiff = info.remaining.abs();
    final days = absDiff.inDays;
    final hours = absDiff.inHours % 24;
    final minutes = absDiff.inMinutes % 60;

    final String countdownText;
    if (info.status == InjectionCountdownStatus.overdue) {
      countdownText = days > 0 ? '$days gün $hours saat gecikti' : '$hours saat gecikti';
    } else if (days > 0) {
      countdownText = '$days gün $hours saat';
    } else if (hours > 0) {
      countdownText = '$hours saat $minutes dk';
    } else {
      countdownText = '$minutes dk';
    }

    final Color statusColor = switch (info.status) {
      InjectionCountdownStatus.dueToday => AppColors.positiveGreen,
      InjectionCountdownStatus.overdue => AppColors.warningAmber,
      InjectionCountdownStatus.scheduled => AppColors.textPrimary,
    };

    final latestDose = widget.injectionsDesc.isNotEmpty
        ? widget.injectionsDesc.first.doseMg
        : widget.profile.currentDoseMg;
    final remainingMg = widget.profile.remainingMg;
    final int? remainingDoseCount = (remainingMg != null && latestDose > 0)
        ? (remainingMg / latestDose).floor()
        : null;
    final DateTime? estimatedRunOutDate =
        (remainingDoseCount != null && remainingDoseCount > 0)
            ? (info.nextDueDate.isAfter(DateTime.now())
                    ? info.nextDueDate
                    : DateTime.now())
                .add(
                Duration(
                  days: remainingDoseCount * widget.profile.injectionIntervalDays,
                ),
              )
            : null;

    final String stockText;
    if (remainingMg == null) {
      stockText = 'Eldeki: Miktar girilmedi';
    } else if (remainingDoseCount == 0) {
      stockText = 'Eldeki: ${formatDoseMg(remainingMg)} (Doza yetmiyor)';
    } else {
      final dateStr = estimatedRunOutDate != null
          ? ' • ~${formatShortDateTr(estimatedRunOutDate)} bitiş'
          : '';
      stockText =
          'Eldeki: ${formatDoseMg(remainingMg)} ($remainingDoseCount doz$dateStr)';
    }
    final bool isLowStock =
        remainingDoseCount != null && remainingDoseCount <= 1;

    return InkWell(
      onTap: widget.onCardTap,
      borderRadius: BorderRadius.circular(16),
      child: GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Sonraki Enjeksiyon',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                formatDoseMg(latestDose),
                style: AppTextStyles.numeric(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.positiveGreen,
                ),
              ),
              if (widget.onCardTap != null) ...[
                const SizedBox(width: 4),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 16,
                  color: AppColors.textMuted,
                ),
              ],
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      countdownText,
                      style: AppTextStyles.numeric(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatDateTimeTr(info.nextDueDate),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton(
                onPressed: widget.onLogInjectionTap,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                ),
                child: const Text('Enjeksiyon Ekle'),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(color: AppColors.cardBorder, height: 1),
          const SizedBox(height: 12),
          InkWell(
            onTap: widget.onEditStockTap,
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    stockText,
                    style: AppTextStyles.numeric(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isLowStock
                          ? AppColors.warningAmber
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'Düzenle',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}
