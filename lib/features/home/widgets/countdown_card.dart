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
  });

  final UserProfile profile;
  final List<InjectionLog> injectionsDesc;
  final VoidCallback onLogInjectionTap;

  @override
  State<InjectionCountdownCard> createState() => _InjectionCountdownCardState();
}

class _InjectionCountdownCardState extends State<InjectionCountdownCard> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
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

    final (String badgeText, Color badgeColor, IconData badgeIcon) =
        switch (info.status) {
      InjectionCountdownStatus.dueToday => (
          'Bugün Enjeksiyon Günü!',
          AppColors.positiveGreen,
          Icons.notifications_active_rounded,
        ),
      InjectionCountdownStatus.overdue => (
          'Gecikti',
          AppColors.dangerCoral,
          Icons.warning_amber_rounded,
        ),
      InjectionCountdownStatus.scheduled => (
          'Planlandı',
          AppColors.accentOrangeSoft,
          Icons.event_available_rounded,
        ),
    };

    final latestDose = widget.injectionsDesc.isNotEmpty
        ? widget.injectionsDesc.first.doseMg
        : widget.profile.currentDoseMg;

    return GlassCard(
      gradient: AppGradients.heroCard,
      borderColor: AppColors.accentOrange.withValues(alpha: 0.4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                'Sonraki Enjeksiyon',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.white70,
                ),
              ),
              const Spacer(),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: badgeColor.withValues(alpha: 0.6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(badgeIcon, size: 14, color: badgeColor),
                    const SizedBox(width: 5),
                    Text(
                      badgeText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: badgeColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              _TimeUnitBox(value: days.toString(), label: 'Gün'),
              const SizedBox(width: 10),
              _TimeUnitBox(
                value: hours.toString().padLeft(2, '0'),
                label: 'Saat',
              ),
              const SizedBox(width: 10),
              _TimeUnitBox(
                value: minutes.toString().padLeft(2, '0'),
                label: 'Dakika',
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    formatDoseMg(latestDose),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    info.status == InjectionCountdownStatus.overdue
                        ? 'geçen süre'
                        : 'kalan süre',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Colors.white60,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(
                Icons.schedule_rounded,
                size: 16,
                color: Colors.white70,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  formatDateTimeTr(info.nextDueDate),
                  style: const TextStyle(
                    fontSize: 13,
                    color: Colors.white70,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: widget.onLogInjectionTap,
                style: TextButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.black26,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Enjeksiyon Gir'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeUnitBox extends StatelessWidget {
  const _TimeUnitBox({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: Colors.white60,
            ),
          ),
        ],
      ),
    );
  }
}
