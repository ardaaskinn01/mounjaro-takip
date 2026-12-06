import 'package:flutter/material.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/widgets/empty_state_card.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/side_effect_log.dart';
import 'package:mounjaro/features/injections/widgets/injection_form_sheet.dart';
import 'package:mounjaro/features/injections/widgets/side_effect_form_sheet.dart';
import 'package:mounjaro/features/injections/widgets/site_rotation_card.dart';

enum _HistoryFilter { all, injections, sideEffects }

class _TimelineEntry {
  const _TimelineEntry.injection(this.injection)
      : sideEffect = null,
        timestamp = injection;

  const _TimelineEntry.sideEffect(this.sideEffect)
      : injection = null,
        timestamp = sideEffect;

  final InjectionLog? injection;
  final SideEffectLog? sideEffect;
  final Object? timestamp;

  DateTime get dateTime =>
      injection != null ? injection!.timestamp : sideEffect!.timestamp;
}

class InjectionsScreen extends StatefulWidget {
  const InjectionsScreen({
    super.key,
    required this.controller,
    this.onOpenQuickBackfill,
  });

  final AppDataController controller;
  final VoidCallback? onOpenQuickBackfill;

  @override
  State<InjectionsScreen> createState() => _InjectionsScreenState();
}

class _InjectionsScreenState extends State<InjectionsScreen> {
  _HistoryFilter _filter = _HistoryFilter.all;

  Future<bool> _confirmDelete(BuildContext context, String label) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.espressoBlack,
        title: const Text('Kaydı Sil'),
        content: Text('$label kaydını kalıcı olarak silmek istediğine emin misin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.dangerCoral),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  List<_TimelineEntry> _buildTimeline() {
    final items = <_TimelineEntry>[];
    if (_filter != _HistoryFilter.sideEffects) {
      items.addAll(widget.controller.injections.map(_TimelineEntry.injection));
    }
    if (_filter != _HistoryFilter.injections) {
      items.addAll(widget.controller.sideEffects.map(_TimelineEntry.sideEffect));
    }
    items.sort((a, b) => b.dateTime.compareTo(a.dateTime));
    return items;
  }

  @override
  Widget build(BuildContext context) {
    final timeline = _buildTimeline();
    final lastSite = widget.controller.latestInjection?.site;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Enjeksiyon Takibi',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (widget.onOpenQuickBackfill != null)
                TextButton.icon(
                  onPressed: widget.onOpenQuickBackfill,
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
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => showInjectionFormSheet(
                    context,
                    controller: widget.controller,
                  ),
                  icon: const Icon(Icons.vaccines_rounded, size: 18),
                  label: const Text('Enjeksiyon Ekle'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => showSideEffectFormSheet(
                    context,
                    controller: widget.controller,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.warningAmber,
                    side: BorderSide(
                      color: AppColors.warningAmber.withValues(alpha: 0.55),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.healing_rounded, size: 18),
                  label: const Text('Yan Etki Ekle'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SiteRotationCard(
            lastSite: lastSite,
            onSelectSite: (site) => showInjectionFormSheet(
              context,
              controller: widget.controller,
              preselectedSite: site,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Text(
                'Geçmiş Kayıtlar',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${timeline.length} kayıt',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SegmentedButton<_HistoryFilter>(
            selected: {_filter},
            onSelectionChanged: (s) => setState(() => _filter = s.first),
            style: ButtonStyle(
              backgroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.accentOrange;
                }
                return AppColors.cardSurface;
              }),
              foregroundColor: WidgetStateProperty.all(Colors.white),
            ),
            segments: const [
              ButtonSegment(value: _HistoryFilter.all, label: Text('Tümü')),
              ButtonSegment(
                value: _HistoryFilter.injections,
                label: Text('Enjeksiyonlar'),
              ),
              ButtonSegment(
                value: _HistoryFilter.sideEffects,
                label: Text('Yan Etkiler'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (timeline.isEmpty)
            EmptyStateCard(
              icon: Icons.vaccines_outlined,
              title: 'Henüz enjeksiyon veya yan etki kaydı yok',
              subtitle:
                  'İlk enjeksiyonunu kaydederek geri sayımı ve akıllı bölge rotasyonunu başlatabilir, ya da 8 aylık eski notlarını hızlıca girebilirsin.',
              primaryActionLabel: 'Enjeksiyon Ekle',
              onPrimaryAction: () => showInjectionFormSheet(
                context,
                controller: widget.controller,
              ),
              secondaryActionLabel:
                  widget.onOpenQuickBackfill != null ? 'Hızlı Geçmiş' : null,
              onSecondaryAction: widget.onOpenQuickBackfill,
            )
          else
            ...timeline.map((entry) {
              if (entry.injection != null) {
                final inj = entry.injection!;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Dismissible(
                    key: ValueKey('inj_${inj.id}'),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: AppColors.dangerCoral.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: AppColors.dangerCoral,
                      ),
                    ),
                    confirmDismiss: (_) => _confirmDelete(
                      context,
                      '${formatDoseMg(inj.doseMg)} (${formatShortDateTr(inj.timestamp)})',
                    ),
                    onDismissed: (_) {
                      if (inj.id != null) {
                        widget.controller.deleteInjection(inj.id!);
                      }
                    },
                    child: InkWell(
                      onTap: () => showInjectionFormSheet(
                        context,
                        controller: widget.controller,
                        initial: inj,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      child: GlassCard(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.accentOrange
                                    .withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.vaccines_rounded,
                                color: AppColors.accentOrangeSoft,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${formatDoseMg(inj.doseMg)} • ${inj.site.label}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    formatDateTimeTr(inj.timestamp),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  if (inj.note != null &&
                                      inj.note!.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      inj.note!,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              tooltip: 'Sil',
                              onPressed: () async {
                                if (inj.id == null) return;
                                final ok = await _confirmDelete(
                                  context,
                                  '${formatDoseMg(inj.doseMg)} (${formatShortDateTr(inj.timestamp)})',
                                );
                                if (ok) {
                                  await widget.controller.deleteInjection(inj.id!);
                                }
                              },
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                size: 20,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }

              final se = entry.sideEffect!;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Dismissible(
                  key: ValueKey('se_${se.id}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: AppColors.dangerCoral.withValues(alpha: 0.25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(
                      Icons.delete_outline_rounded,
                      color: AppColors.dangerCoral,
                    ),
                  ),
                  confirmDismiss: (_) => _confirmDelete(
                    context,
                    'Yan etki (${formatShortDateTr(se.timestamp)})',
                  ),
                  onDismissed: (_) {
                    if (se.id != null) {
                      widget.controller.deleteSideEffect(se.id!);
                    }
                  },
                  child: InkWell(
                    onTap: () => showSideEffectFormSheet(
                      context,
                      controller: widget.controller,
                      initial: se,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    child: GlassCard(
                      padding: const EdgeInsets.all(14),
                      borderColor:
                          AppColors.warningAmber.withValues(alpha: 0.25),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.warningAmber
                                  .withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: const Icon(
                              Icons.healing_rounded,
                              color: AppColors.warningAmber,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        se.symptoms.join(', '),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.warningAmber
                                            .withValues(alpha: 0.18),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        'Şiddet ${se.severity}/5',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.warningAmber,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${formatDateTimeTr(se.timestamp)}${se.doseMg != null ? ' • ${formatDoseMg(se.doseMg!)}' : ''}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                if (se.note != null &&
                                    se.note!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    se.note!,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Sil',
                            onPressed: () async {
                              if (se.id == null) return;
                              final ok = await _confirmDelete(
                                context,
                                'Yan etki (${formatShortDateTr(se.timestamp)})',
                              );
                              if (ok) {
                                await widget.controller.deleteSideEffect(se.id!);
                              }
                            },
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 20,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
