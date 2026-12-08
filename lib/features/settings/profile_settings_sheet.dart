import 'package:flutter/material.dart';
import 'package:mounjaro/core/services/backup_service.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/user_profile.dart';

Future<void> showProfileSettingsSheet(
  BuildContext context, {
  required AppDataController controller,
  VoidCallback? onOpenQuickBackfill,
  VoidCallback? onOpenSupplements,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ProfileSettingsSheet(
      controller: controller,
      onOpenQuickBackfill: onOpenQuickBackfill,
      onOpenSupplements: onOpenSupplements,
    ),
  );
}

class _ProfileSettingsSheet extends StatefulWidget {
  const _ProfileSettingsSheet({
    required this.controller,
    this.onOpenQuickBackfill,
    this.onOpenSupplements,
  });

  final AppDataController controller;
  final VoidCallback? onOpenQuickBackfill;
  final VoidCallback? onOpenSupplements;

  @override
  State<_ProfileSettingsSheet> createState() => _ProfileSettingsSheetState();
}

class _ProfileSettingsSheetState extends State<_ProfileSettingsSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _startWeightCtrl;
  late final TextEditingController _targetWeightCtrl;
  late final TextEditingController _heightCtrl;
  late final TextEditingController _remainingMgCtrl;

  late double _doseMg;
  late int _weekday;
  late TimeOfDay _time;
  late int _intervalDays;
  late bool _reminderEnabled;
  late bool _reminderDayBeforeEnabled;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.controller.profile;
    _startWeightCtrl = TextEditingController(
      text: p != null ? formatDecimal(p.startingWeightKg) : '',
    );
    _targetWeightCtrl = TextEditingController(
      text: p != null ? formatDecimal(p.targetWeightKg) : '',
    );
    _heightCtrl = TextEditingController(
      text: p?.heightCm != null ? formatDecimal(p!.heightCm!, decimals: 0) : '',
    );
    _remainingMgCtrl = TextEditingController(
      text: p?.remainingMg != null ? formatDecimal(p!.remainingMg!) : '',
    );
    _doseMg = p?.currentDoseMg ?? 2.5;
    _weekday = p?.preferredInjectionWeekday ?? DateTime.sunday;
    _time = TimeOfDay(
      hour: p?.preferredInjectionHour ?? 20,
      minute: p?.preferredInjectionMinute ?? 0,
    );
    _intervalDays = p?.injectionIntervalDays ?? 7;
    _reminderEnabled = p?.reminderEnabled ?? true;
    _reminderDayBeforeEnabled = p?.reminderDayBeforeEnabled ?? true;
  }

  @override
  void dispose() {
    _startWeightCtrl.dispose();
    _targetWeightCtrl.dispose();
    _heightCtrl.dispose();
    _remainingMgCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      helpText: 'Hatırlatıcı Saati',
    );
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    final existing = widget.controller.profile;
    final now = DateTime.now();
    final startW = parseDecimalTr(_startWeightCtrl.text)!;
    final targetW = parseDecimalTr(_targetWeightCtrl.text)!;
    final height = parseDecimalTr(_heightCtrl.text);
    final remainingMg = parseDecimalTr(_remainingMgCtrl.text);

    final updated = (existing ??
            UserProfile(
              startingWeightKg: startW,
              targetWeightKg: targetW,
              createdAt: now,
              updatedAt: now,
            ))
        .copyWith(
      startingWeightKg: startW,
      targetWeightKg: targetW,
      heightCm: height,
      clearHeightCm: height == null,
      remainingMg: remainingMg,
      clearRemainingMg: remainingMg == null,
      currentDoseMg: _doseMg,
      preferredInjectionWeekday: _weekday,
      preferredInjectionHour: _time.hour,
      preferredInjectionMinute: _time.minute,
      injectionIntervalDays: _intervalDays,
      reminderEnabled: _reminderEnabled,
      reminderDayBeforeEnabled: _reminderDayBeforeEnabled,
      updatedAt: now,
    );

    await widget.controller.saveProfile(updated);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        border: Border(top: BorderSide(color: AppColors.cardBorder)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.cardBorder,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text(
                      'Ayarlar',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // GRUP 1: Vücut & Hedefler
                const _SectionHeader(title: 'Vücut & Hedefler'),
                GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _startWeightCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Başlangıç (kg)',
                              ),
                              validator: (v) {
                                final val = parseDecimalTr(v);
                                if (val == null || val < 25 || val > 350) {
                                  return '25-350 kg';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _targetWeightCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Hedef (kg)',
                              ),
                              validator: (v) {
                                final val = parseDecimalTr(v);
                                if (val == null || val < 25 || val > 350) {
                                  return '25-350 kg';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _heightCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Boy (cm)',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return null;
                                final val = parseDecimalTr(v);
                                if (val == null || val < 100 || val > 240) {
                                  return '100 - 240 cm';
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextFormField(
                              controller: _remainingMgCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Eldeki (mg)',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return null;
                                final val = parseDecimalTr(v);
                                if (val == null || val < 0 || val > 500) {
                                  return '0 - 500 mg';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Mevcut Doz',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: kMounjaroDoses.map((dose) {
                          final selected = _doseMg == dose;
                          return ChoiceChip(
                            label: Text(formatDoseMg(dose)),
                            selected: selected,
                            selectedColor: AppColors.accentGreen,
                            backgroundColor: AppColors.cardSurfaceElevated,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              color: selected
                                  ? AppColors.background
                                  : AppColors.textSecondary,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.accentGreen
                                  : AppColors.cardBorder,
                            ),
                            onSelected: (_) => setState(() => _doseMg = dose),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // GRUP 2: Hatırlatıcılar
                const _SectionHeader(title: 'Hatırlatıcılar'),
                GlassCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: List.generate(7, (idx) {
                          final wd = idx + 1;
                          final selected = _weekday == wd;
                          return ChoiceChip(
                            label: Text(weekdayNameTr(wd)),
                            selected: selected,
                            selectedColor: AppColors.accentGreen,
                            backgroundColor: AppColors.cardSurfaceElevated,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              color: selected
                                  ? AppColors.background
                                  : AppColors.textSecondary,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.accentGreen
                                  : AppColors.cardBorder,
                            ),
                            onSelected: (_) => setState(() => _weekday = wd),
                          );
                        }),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: InkWell(
                              onTap: _pickTime,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 14,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.cardSurfaceElevated,
                                  borderRadius: BorderRadius.circular(12),
                                  border:
                                      Border.all(color: AppColors.cardBorder),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.schedule_rounded,
                                      size: 18,
                                      color: AppColors.accentPink,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      timeOfDayLabel(_time),
                                      style: AppTextStyles.numeric(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<int>(
                              value: _intervalDays,
                              dropdownColor: AppColors.cardSurfaceElevated,
                              decoration: const InputDecoration(
                                labelText: 'Aralık',
                              ),
                              items: const [5, 6, 7, 10, 14]
                                  .map(
                                    (d) => DropdownMenuItem(
                                      value: d,
                                      child: Text('$d günde bir'),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (v) {
                                if (v != null) {
                                  setState(() => _intervalDays = v);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.accentPink,
                        title: const Text('Enjeksiyon Hatırlatıcısı'),
                        value: _reminderEnabled,
                        onChanged: (v) =>
                            setState(() => _reminderEnabled = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        activeColor: AppColors.accentPink,
                        title: const Text('1 Gün Önce Hatırlat'),
                        value: _reminderDayBeforeEnabled,
                        onChanged: _reminderEnabled
                            ? (v) =>
                                setState(() => _reminderDayBeforeEnabled = v)
                            : null,
                      ),
                      if (widget.onOpenSupplements != null) ...[
                        const Divider(color: AppColors.cardBorder, height: 1),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(
                            Icons.medication_outlined,
                            color: AppColors.accentPink,
                          ),
                          title: const Text('Takviye Hatırlatıcıları'),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: AppColors.textMuted,
                          ),
                          onTap: () {
                            Navigator.of(context).pop();
                            widget.onOpenSupplements!();
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // GRUP 3: Yedekleme & Rapor
                const _SectionHeader(title: 'Yedekleme & Rapor'),
                GlassCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(
                          Icons.description_outlined,
                          color: AppColors.accentPink,
                        ),
                        title: const Text('Klinik Özet Paylaş'),
                        subtitle: const Text(
                          'Doktor kontrolü için okunaklı kilo, doz ve yan etki özeti',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.ios_share_rounded,
                          size: 18,
                          color: AppColors.textMuted,
                        ),
                        onTap: () async {
                          await BackupService.instance.shareClinicalSummary(
                            profile: widget.controller.profile,
                            weightsDesc: widget.controller.weights,
                            injectionsDesc: widget.controller.injections,
                            measurementsDesc: widget.controller.measurements,
                            sideEffectsDesc: widget.controller.sideEffects,
                          );
                        },
                      ),
                      const Divider(color: AppColors.cardBorder, height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.ios_share_rounded,
                          color: AppColors.textSecondary,
                        ),
                        title: const Text('JSON Yedeği Dışa Aktar'),
                        onTap: () async {
                          try {
                            await BackupService.instance
                                .exportAndShareBackup();
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Hata: $e')),
                              );
                            }
                          }
                        },
                      ),
                      const Divider(color: AppColors.cardBorder, height: 1),
                      ListTile(
                        leading: const Icon(
                          Icons.restore_rounded,
                          color: AppColors.textSecondary,
                        ),
                        title: const Text('JSON Yedeğinden Geri Yükle'),
                        onTap: () async {
                          try {
                            final restored = await BackupService.instance
                                .pickAndRestoreBackup();
                            if (restored) {
                              await widget.controller.loadAll();
                              if (context.mounted) {
                                Navigator.of(context).pop();
                              }
                            }
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Hata: $e')),
                              );
                            }
                          }
                        },
                      ),
                      if (widget.onOpenQuickBackfill != null) ...[
                        const Divider(color: AppColors.cardBorder, height: 1),
                        ListTile(
                          leading: const Icon(
                            Icons.history_edu_rounded,
                            color: AppColors.accentPink,
                          ),
                          title: const Text('Geçmişten Hızlı Giriş'),
                          onTap: () {
                            Navigator.of(context).pop();
                            widget.onOpenQuickBackfill!();
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.background,
                          ),
                        )
                      : const Text('Değişiklikleri Kaydet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.textSecondary,
        ),
      ),
    );
  }
}
