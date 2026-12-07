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
  const _TimelineEntry.injection(this.injection) : sideEffect = null;

  const _TimelineEntry.sideEffect(this.sideEffect) : injection = null;

  final InjectionLog? injection;
  final SideEffectLog? sideEffect;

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
        backgroundColor: AppColors.cardSurface,
        title: const Text('Kaydı Sil'),
        content:
            Text('$label kaydını kalıcı olarak silmek istediğine emin misin?'),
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

  List<_TimelineMonthGroup> _groupByMonth(List<_TimelineEntry> items) {
    final groups = <_TimelineMonthGroup>[];
    for (final item in items) {
      final dt = item.dateTime;
      if (groups.isEmpty ||
          groups.last.year != dt.year ||
          groups.last.month != dt.month) {
        groups.add(
          _TimelineMonthGroup(
            year: dt.year,
            month: dt.month,
            title: formatMonthYearTr(dt),
            items: [item],
          ),
        );
      } else {
        groups.last.items.add(item);
      }
    }
    return groups;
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
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              if (widget.onOpenQuickBackfill != null)
                TextButton(
                  onPressed: widget.onOpenQuickBackfill,
                  child: const Text(
                    'Hızlı Geçmiş',
                    style: TextStyle(color: AppColors.positiveGreen),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => showInjectionFormSheet(
                    context,
                    controller: widget.controller,
                  ),
                  child: const Text('Enjeksiyon Ekle'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => showSideEffectFormSheet(
                    context,
                    controller: widget.controller,
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.textPrimary,
                    side: const BorderSide(color: AppColors.cardBorder),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Yan Etki Ekle'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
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
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                '${timeline.length} kayıt',
                style: AppTextStyles.numeric(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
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
                  return AppColors.accentGreen;
                }
                return AppColors.cardSurface;
              }),
              foregroundColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.background;
                }
                return AppColors.textSecondary;
              }),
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
            _filter == _HistoryFilter.sideEffects
                ? EmptyStateCard(
                    icon: Icons.healing_rounded,
                    title: 'Henüz yan etki kaydı yok',
                    subtitle:
                        'Yaşadığın belirtileri, şiddetini ve tarihini kaydedebilirsin.',
                    primaryActionLabel: 'Yan Etki Ekle',
                    onPrimaryAction: () => showSideEffectFormSheet(
                      context,
                      controller: widget.controller,
                    ),
                  )
                : EmptyStateCard(
                    icon: Icons.vaccines_outlined,
                    title: 'Henüz kayıt yok',
                    subtitle:
                        'Yeni bir enjeksiyon ekleyebilir veya eski notların için Hızlı Geçmiş\'i kullanabilirsin.',
                    primaryActionLabel: 'Enjeksiyon Ekle',
                    onPrimaryAction: () => showInjectionFormSheet(
                      context,
                      controller: widget.controller,
                    ),
                    secondaryActionLabel: widget.onOpenQuickBackfill != null
                        ? 'Hızlı Geçmiş'
                        : null,
                    onSecondaryAction: widget.onOpenQuickBackfill,
                  )
          else
            ..._buildGroupedTimeline(timeline),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedTimeline(List<_TimelineEntry> timeline) {
    final groups = _groupByMonth(timeline);
    final widgets = <Widget>[];
    for (final group in groups) {
      final injCount = group.items.where((e) => e.injection != null).length;
      final seCount = group.items.where((e) => e.sideEffect != null).length;
      final summaryParts = <String>[
        if (injCount > 0) '$injCount enjeksiyon',
        if (seCount > 0) '$seCount yan etki',
      ];
      widgets.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Row(
            children: [
              Text(
                group.title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const Spacer(),
              Text(
                summaryParts.join(' • '),
                style: AppTextStyles.numeric(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      );
      for (final entry in group.items) {
        if (entry.injection != null) {
          final inj = entry.injection!;
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Dismissible(
                key: ValueKey('inj_${inj.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: AppColors.dangerCoral.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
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
                  borderRadius: BorderRadius.circular(16),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${formatDoseMg(inj.doseMg)} • ${inj.site.label}',
                                style: AppTextStyles.numeric(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                formatDateTimeTr(inj.timestamp),
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (inj.note != null && inj.note!.isNotEmpty) ...[
                                const SizedBox(height: 3),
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
                            size: 19,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        } else {
          final se = entry.sideEffect!;
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Dismissible(
                key: ValueKey('se_${se.id}'),
                direction: DismissDirection.endToStart,
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  decoration: BoxDecoration(
                    color: AppColors.dangerCoral.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(16),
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
                  borderRadius: BorderRadius.circular(16),
                  child: GlassCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${se.symptoms.join(', ')} (${se.severity}/5)',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.warningAmber,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                '${formatDateTimeTr(se.timestamp)}${se.doseMg != null ? ' • ${formatDoseMg(se.doseMg!)}' : ''}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              if (se.note != null && se.note!.isNotEmpty) ...[
                                const SizedBox(height: 3),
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
                            size: 19,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }
      }
      widgets.add(const SizedBox(height: 6));
    }
    return widgets;
  }
}

class _TimelineMonthGroup {
  const _TimelineMonthGroup({
    required this.year,
    required this.month,
    required this.title,
    required this.items,
  });

  final int year;
  final int month;
  final String title;
  final List<_TimelineEntry> items;
}
