import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/data/models/weight_log.dart';

Future<void> showWeightFormSheet(
  BuildContext context, {
  required AppDataController controller,
  WeightLog? initial,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _WeightFormSheet(controller: controller, initial: initial),
  );
}

class _WeightFormSheet extends StatefulWidget {
  const _WeightFormSheet({required this.controller, this.initial});

  final AppDataController controller;
  final WeightLog? initial;

  @override
  State<_WeightFormSheet> createState() => _WeightFormSheetState();
}

class _WeightFormSheetState extends State<_WeightFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late DateTime _timestamp;
  late final TextEditingController _weightCtrl;
  late final TextEditingController _noteCtrl;
  bool _isSaving = false;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _timestamp = initial?.timestamp ?? DateTime.now();
    _weightCtrl = TextEditingController(
      text: initial != null ? formatDecimal(initial.weightKg) : '',
    );
    _noteCtrl = TextEditingController(text: initial?.note ?? '');
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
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
      helpText: 'Kilo Ölçüm Tarihi',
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
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    final kg = parseDecimalTr(_weightCtrl.text)!;
    final note = _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim();

    if (_isEditing) {
      await widget.controller.updateWeight(
        widget.initial!.copyWith(
          timestamp: _timestamp,
          weightKg: kg,
          note: note,
          clearNote: note == null,
        ),
      );
    } else {
      await widget.controller.addWeight(
        WeightLog(
          timestamp: _timestamp,
          weightKg: kg,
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
            _isEditing ? 'Kilo kaydı güncellendi.' : 'Kilo kaydedildi.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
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
                    Text(
                      _isEditing ? 'Kilo Kaydını Düzenle' : 'Kilo Kaydı Ekle',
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
                                color: AppColors.positiveGreen,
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
                                color: AppColors.positiveGreen,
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
                const SizedBox(height: 14),
                TextFormField(
                  controller: _weightCtrl,
                  autofocus: !_isEditing,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Kilo (kg)',
                    hintText: 'Örn: 76,4',
                  ),
                  validator: (v) {
                    final val = parseDecimalTr(v);
                    if (val == null || val < 25 || val > 350) {
                      return 'Geçerli bir kilo gir (25 - 350 kg)';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Not (opsiyonel)',
                    hintText: 'Örn: Sabah aç karnına...',
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(_isEditing ? 'Güncelle' : 'Kiloyu Kaydet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
