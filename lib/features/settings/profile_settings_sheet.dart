import 'package:flutter/material.dart';
import 'package:mounjaro/core/services/backup_service.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/user_profile.dart';

Future<void> showProfileSettingsSheet(
  BuildContext context, {
  required AppDataController controller,
  VoidCallback? onOpenQuickBackfill,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _ProfileSettingsSheet(
      controller: controller,
      onOpenQuickBackfill: onOpenQuickBackfill,
    ),
  );
}

class _ProfileSettingsSheet extends StatefulWidget {
  const _ProfileSettingsSheet({
    required this.controller,
    this.onOpenQuickBackfill,
  });

  final AppDataController controller;
  final VoidCallback? onOpenQuickBackfill;

  @override
  State<_ProfileSettingsSheet> createState() => _ProfileSettingsSheetState();
}

class _ProfileSettingsSheetState extends State<_ProfileSettingsSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _startWeightCtrl;
  late final TextEditingController _targetWeightCtrl;
  late final TextEditingController _heightCtrl;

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
    _doseMg = p?.currentDoseMg ?? 2.5;
    _weekday = p?.preferredInjectionWeekday ?? DateTime.sunday;
    _time = TimeOfDay(
      hour: p?.preferredInjectionHour ?? 20,
      minute: p?.preferredInjectionMinute ?? 0,
    );
    _intervalDays = p?.injectionIntervalDays ?? 7;
    _reminderEnabled = p?.reminderEnabled ?? true;
    _reminderDayBeforeEnabled = p?.reminderDayBeforeEnabled ?? false;
  }

  @override
  void dispose() {
    _startWeightCtrl.dispose();
    _targetWeightCtrl.dispose();
    _heightCtrl.dispose();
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
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil ve ayarlar güncellendi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        gradient: AppGradients.mainBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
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
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Text(
                      'Profil ve Ayarlar',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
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
                const SizedBox(height: 12),
                if (widget.onOpenQuickBackfill != null) ...[
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onOpenQuickBackfill!();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.positiveGreenLight,
                      side: BorderSide(
                        color: AppColors.positiveGreen.withValues(alpha: 0.45),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.history_edu_rounded),
                    label: const Text('Geçmişten Hızlı Giriş Sihirbazını Aç'),
                  ),
                  const SizedBox(height: 16),
                ],
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _startWeightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Başlangıç Kilosu (kg)',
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
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _targetWeightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Hedef Kilo (kg)',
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
                const SizedBox(height: 12),
                TextFormField(
                  controller: _heightCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Boy (cm - VKİ için)',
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
                const SizedBox(height: 16),
                const Text(
                  'Mevcut Doz',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: kMounjaroDoses.map((dose) {
                    final selected = _doseMg == dose;
                    return ChoiceChip(
                      label: Text(formatDoseMg(dose)),
                      selected: selected,
                      selectedColor: AppColors.accentOrange,
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : AppColors.textSecondary,
                      ),
                      side: BorderSide(
                        color: selected
                            ? AppColors.accentOrange
                            : AppColors.cardBorder,
                      ),
                      onSelected: (_) => setState(() => _doseMg = dose),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Enjeksiyon Günü, Saati ve Aralığı',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: List.generate(7, (idx) {
                    final wd = idx + 1;
                    final selected = _weekday == wd;
                    return ChoiceChip(
                      label: Text(weekdayNameTr(wd)),
                      selected: selected,
                      selectedColor: AppColors.accentOrange,
                      backgroundColor: Colors.white.withValues(alpha: 0.06),
                      labelStyle: TextStyle(
                        fontSize: 12,
                        color: selected ? Colors.white : AppColors.textSecondary,
                      ),
                      side: BorderSide(
                        color: selected
                            ? AppColors.accentOrange
                            : AppColors.cardBorder,
                      ),
                      onSelected: (_) => setState(() => _weekday = wd),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _pickTime,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.06),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.cardBorder),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.schedule_rounded,
                                size: 20,
                                color: AppColors.accentOrangeSoft,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                timeOfDayLabel(_time),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: _intervalDays,
                        dropdownColor: AppColors.espressoBlack,
                        decoration: const InputDecoration(
                          labelText: 'Aralık (Gün)',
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
                          if (v != null) setState(() => _intervalDays = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.positiveGreen,
                  title: const Text('Enjeksiyon Hatırlatıcısı'),
                  subtitle: const Text(
                    'Planlanan gün ve saatte bildirim al',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  value: _reminderEnabled,
                  onChanged: (v) => setState(() => _reminderEnabled = v),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  activeColor: AppColors.positiveGreen,
                  title: const Text('1 Gün Önce Hatırlat'),
                  subtitle: const Text(
                    'Enjeksiyondan 24 saat önce ön bildirim',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
                  ),
                  value: _reminderDayBeforeEnabled,
                  onChanged: _reminderEnabled
                      ? (v) => setState(() => _reminderDayBeforeEnabled = v)
                      : null,
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.cardBorder),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Veri Yedekleme (TestFlight Güvenliği)',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Tüm verilerini JSON olarak kaydedip paylaşabilir veya yedekten geri yükleyebilirsin.',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                try {
                                  await BackupService.instance
                                      .exportAndShareBackup();
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Yedekleme hatası: $e'),
                                      ),
                                    );
                                  }
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.positiveGreenLight,
                                side: BorderSide(
                                  color: AppColors.positiveGreen
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                              icon: const Icon(Icons.ios_share_rounded, size: 17),
                              label: const Text('Dışa Aktar'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () async {
                                try {
                                  final restored = await BackupService.instance
                                      .pickAndRestoreBackup();
                                  if (restored) {
                                    await widget.controller.loadAll();
                                    if (context.mounted) {
                                      Navigator.of(context).pop();
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Yedek başarıyla geri yüklendi.',
                                          ),
                                        ),
                                      );
                                    }
                                  }
                                } catch (e) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content:
                                            Text('Geri yükleme hatası: $e'),
                                      ),
                                    );
                                  }
                                }
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.accentOrangeSoft,
                                side: BorderSide(
                                  color: AppColors.accentOrange
                                      .withValues(alpha: 0.4),
                                ),
                              ),
                              icon: const Icon(Icons.restore_rounded, size: 17),
                              label: const Text('Geri Yükle'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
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
