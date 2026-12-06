import 'package:flutter/material.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/side_effect_log.dart';

Future<void> showSideEffectFormSheet(
  BuildContext context, {
  required AppDataController controller,
  SideEffectLog? initial,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _SideEffectFormSheet(
      controller: controller,
      initial: initial,
    ),
  );
}

class _SideEffectFormSheet extends StatefulWidget {
  const _SideEffectFormSheet({
    required this.controller,
    this.initial,
  });

  final AppDataController controller;
  final SideEffectLog? initial;

  @override
  State<_SideEffectFormSheet> createState() => _SideEffectFormSheetState();
}

class _SideEffectFormSheetState extends State<_SideEffectFormSheet> {
  late DateTime _timestamp;
  late Set<String> _selectedSymptoms;
  late int _severity;
  double? _doseMg;
  late final TextEditingController _noteCtrl;
  bool _isSaving = false;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _timestamp = initial?.timestamp ?? DateTime.now();
    _selectedSymptoms = {...(initial?.symptoms ?? [])};
    _severity = initial?.severity ?? 2;
    _doseMg = initial?.doseMg ??
        widget.controller.latestInjection?.doseMg ??
        widget.controller.profile?.currentDoseMg;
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
      helpText: 'Yan Etki Tarihi',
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
      helpText: 'Saat',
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
    final note = _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim();
    if (_selectedSymptoms.isEmpty && note == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('En az bir belirti seç veya özel not ekle.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final symptoms = _selectedSymptoms.isEmpty
        ? ['Diğer']
        : _selectedSymptoms.toList();

    if (_isEditing) {
      await widget.controller.updateSideEffect(
        widget.initial!.copyWith(
          timestamp: _timestamp,
          symptoms: symptoms,
          severity: _severity,
          doseMg: _doseMg,
          clearDoseMg: _doseMg == null,
          note: note,
          clearNote: note == null,
        ),
      );
    } else {
      await widget.controller.addSideEffect(
        SideEffectLog(
          timestamp: _timestamp,
          symptoms: symptoms,
          severity: _severity,
          doseMg: _doseMg,
          note: note,
          createdAt: DateTime.now(),
        ),
      );
    }

    if (mounted) {
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Yan etki kaydı güncellendi.' : 'Yan etki kaydedildi.',
          ),
        ),
      );
    }
  }

  Color _severityColor(int level) {
    return switch (level) {
      1 => AppColors.positiveGreen,
      2 => AppColors.positiveGreenLight,
      3 => AppColors.warningAmber,
      4 => AppColors.accentOrangeSoft,
      _ => AppColors.dangerCoral,
    };
  }

  String _severityLabel(int level) {
    return switch (level) {
      1 => '1 - Çok Hafif',
      2 => '2 - Hafif',
      3 => '3 - Orta',
      4 => '4 - Belirgin',
      _ => '5 - Şiddetli',
    };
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
                    _isEditing ? 'Yan Etkiyi Düzenle' : 'Yan Etki Kaydı Ekle',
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
                    child: InkWell(
                      onTap: _pickDate,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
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
                              Icons.calendar_today_rounded,
                              size: 17,
                              color: AppColors.warningAmber,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                formatDateTr(_timestamp),
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: InkWell(
                      onTap: _pickTime,
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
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
                              size: 17,
                              color: AppColors.warningAmber,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              formatTimeHm(_timestamp.hour, _timestamp.minute),
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text(
                'Belirtiler (Birden fazla seçebilirsin)',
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
                children: kCommonSideEffects.map((symptom) {
                  final selected = _selectedSymptoms.contains(symptom);
                  return FilterChip(
                    label: Text(symptom),
                    selected: selected,
                    selectedColor: AppColors.warningAmber.withValues(alpha: 0.25),
                    checkmarkColor: AppColors.warningAmber,
                    backgroundColor: Colors.white.withValues(alpha: 0.06),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      color: selected
                          ? AppColors.warningAmber
                          : AppColors.textSecondary,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    side: BorderSide(
                      color: selected
                          ? AppColors.warningAmber
                          : AppColors.cardBorder,
                    ),
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          _selectedSymptoms.add(symptom);
                        } else {
                          _selectedSymptoms.remove(symptom);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const Text(
                    'Şiddet Düzeyi',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    _severityLabel(_severity),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: _severityColor(_severity),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: List.generate(5, (idx) {
                  final level = idx + 1;
                  final selected = _severity == level;
                  final color = _severityColor(level);
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: level == 5 ? 0 : 6),
                      child: InkWell(
                        onTap: () => setState(() => _severity = level),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: selected
                                ? color.withValues(alpha: 0.24)
                                : Colors.white.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected ? color : AppColors.cardBorder,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$level',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: selected ? color : AppColors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<double?>(
                value: _doseMg,
                dropdownColor: AppColors.espressoBlack,
                decoration: const InputDecoration(
                  labelText: 'İlişkili Doz (opsiyonel)',
                ),
                items: [
                  const DropdownMenuItem<double?>(
                    value: null,
                    child: Text('Belirtilmedi'),
                  ),
                  ...kMounjaroDoses.map(
                    (d) => DropdownMenuItem<double?>(
                      value: d,
                      child: Text(formatDoseMg(d)),
                    ),
                  ),
                ],
                onChanged: (v) => setState(() => _doseMg = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _noteCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Özel Not (opsiyonel)',
                  hintText: 'Ne zaman başladı, ne iyi geldi?',
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Güncelle' : 'Yan Etkiyi Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
