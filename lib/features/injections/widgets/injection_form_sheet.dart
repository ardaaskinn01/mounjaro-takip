import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/data/models/injection_log.dart';

Future<void> showInjectionFormSheet(
  BuildContext context, {
  required AppDataController controller,
  InjectionLog? initial,
  InjectionSite? preselectedSite,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _InjectionFormSheet(
      controller: controller,
      initial: initial,
      preselectedSite: preselectedSite,
    ),
  );
}

class _InjectionFormSheet extends StatefulWidget {
  const _InjectionFormSheet({
    required this.controller,
    this.initial,
    this.preselectedSite,
  });

  final AppDataController controller;
  final InjectionLog? initial;
  final InjectionSite? preselectedSite;

  @override
  State<_InjectionFormSheet> createState() => _InjectionFormSheetState();
}

class _InjectionFormSheetState extends State<_InjectionFormSheet> {
  late DateTime _timestamp;
  late double _doseMg;
  late InjectionSite _site;
  late final TextEditingController _noteCtrl;
  bool _isSaving = false;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    final latest = widget.controller.latestInjection;
    final profile = widget.controller.profile;

    _timestamp = initial?.timestamp ?? DateTime.now();
    _doseMg = initial?.doseMg ??
        latest?.doseMg ??
        profile?.currentDoseMg ??
        2.5;
    _site = initial?.site ??
        widget.preselectedSite ??
        latest?.site.nextRecommended() ??
        InjectionSite.rightAbdomen;
    _noteCtrl = TextEditingController(text: initial?.note ?? '');
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _timestamp.isAfter(now) ? now : _timestamp,
      firstDate: DateTime(2020, 1, 1),
      lastDate: now,
      helpText: 'Enjeksiyon Tarihi',
    );
    if (picked != null) {
      setState(() {
        _timestamp = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _timestamp.hour,
          _timestamp.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_timestamp),
      helpText: 'Enjeksiyon Saati',
    );
    if (picked != null) {
      setState(() {
        _timestamp = DateTime(
          _timestamp.year,
          _timestamp.month,
          _timestamp.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    final note = _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim();

    if (_isEditing) {
      await widget.controller.updateInjection(
        widget.initial!.copyWith(
          timestamp: _timestamp,
          doseMg: _doseMg,
          site: _site,
          note: note,
          clearNote: note == null,
        ),
      );
    } else {
      await widget.controller.addInjection(
        InjectionLog(
          timestamp: _timestamp,
          doseMg: _doseMg,
          site: _site,
          note: note,
          createdAt: DateTime.now(),
        ),
      );
    }

    if (mounted) {
      HapticFeedback.mediumImpact();
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Enjeksiyon kaydı güncellendi.'
                : 'Enjeksiyon kaydedildi.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final lastSite = widget.controller.latestInjection?.site;
    final recommendedSite = lastSite?.nextRecommended();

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
                  Text(
                    _isEditing ? 'Enjeksiyonu Düzenle' : 'Yeni Enjeksiyon Ekle',
                    style: const TextStyle(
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
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: _DateTimeBox(
                      icon: Icons.calendar_today_rounded,
                      label: formatDateTr(_timestamp),
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: _DateTimeBox(
                      icon: Icons.schedule_rounded,
                      label: formatTimeHm(_timestamp.hour, _timestamp.minute),
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Mounjaro Dozu (mg)',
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
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selected
                          ? AppColors.accentOrange
                          : AppColors.cardBorder,
                    ),
                    onSelected: (_) {
                      HapticFeedback.selectionClick();
                      setState(() => _doseMg = dose);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              const Text(
                'Enjeksiyon Bölgesi',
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
                children: InjectionSite.values.map((site) {
                  final selected = _site == site;
                  final isRecommended = site == recommendedSite;
                  final suffix = isRecommended
                      ? ' (Önerilen)'
                      : (site == lastSite ? ' (Son)' : '');
                  return ChoiceChip(
                    label: Text('${site.label}$suffix'),
                    selected: selected,
                    selectedColor: AppColors.accentOrange,
                    backgroundColor: isRecommended
                        ? AppColors.positiveGreen.withValues(alpha: 0.14)
                        : Colors.white.withValues(alpha: 0.06),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: selected
                          ? Colors.white
                          : (isRecommended
                              ? AppColors.positiveGreenLight
                              : AppColors.textSecondary),
                    ),
                    side: BorderSide(
                      color: selected
                          ? AppColors.accentOrange
                          : (isRecommended
                              ? AppColors.positiveGreen.withValues(alpha: 0.5)
                              : AppColors.cardBorder),
                    ),
                    onSelected: (_) => setState(() => _site = site),
                  );
                }).toList(),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _noteCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Not (opsiyonel)',
                  hintText: 'Örn: İştah kontrolü iyi, hafif kızarıklık...',
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Güncelle' : 'Enjeksiyonu Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DateTimeBox extends StatelessWidget {
  const _DateTimeBox({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Icon(icon, size: 17, color: AppColors.accentOrangeSoft),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
