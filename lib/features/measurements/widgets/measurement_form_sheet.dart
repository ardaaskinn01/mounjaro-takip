import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';

Future<void> showMeasurementFormSheet(
  BuildContext context, {
  required AppDataController controller,
  BodyMeasurementLog? initial,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) =>
        _MeasurementFormSheet(controller: controller, initial: initial),
  );
}

class _MeasurementFormSheet extends StatefulWidget {
  const _MeasurementFormSheet({required this.controller, this.initial});

  final AppDataController controller;
  final BodyMeasurementLog? initial;

  @override
  State<_MeasurementFormSheet> createState() => _MeasurementFormSheetState();
}

class _MeasurementFormSheetState extends State<_MeasurementFormSheet> {
  late DateTime _timestamp;
  late final TextEditingController _waistCtrl;
  late final TextEditingController _hipCtrl;
  late final TextEditingController _noteCtrl;
  bool _isSaving = false;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _timestamp = initial?.timestamp ?? DateTime.now();
    _waistCtrl = TextEditingController(
      text: initial?.waistCm != null ? formatDecimal(initial!.waistCm!) : '',
    );
    _hipCtrl = TextEditingController(
      text: initial?.hipCm != null ? formatDecimal(initial!.hipCm!) : '',
    );
    _noteCtrl = TextEditingController(text: initial?.note ?? '');
  }

  @override
  void dispose() {
    _waistCtrl.dispose();
    _hipCtrl.dispose();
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
      helpText: 'Ölçüm Tarihi',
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

  Future<void> _save() async {
    final waist = parseDecimalTr(_waistCtrl.text);
    final hip = parseDecimalTr(_hipCtrl.text);
    if (waist == null && hip == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('En az bir ölçü (bel veya basen) girmelisin.'),
        ),
      );
      return;
    }
    if ((waist != null && (waist < 35 || waist > 250)) ||
        (hip != null && (hip < 45 || hip > 260))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen geçerli cm değerleri gir.'),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    final note = _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim();

    if (_isEditing) {
      await widget.controller.updateMeasurement(
        widget.initial!.copyWith(
          timestamp: _timestamp,
          waistCm: waist,
          clearWaist: waist == null,
          hipCm: hip,
          clearHip: hip == null,
          note: note,
          clearNote: note == null,
        ),
      );
    } else {
      await widget.controller.addMeasurement(
        BodyMeasurementLog(
          timestamp: _timestamp,
          waistCm: waist,
          hipCm: hip,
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
            _isEditing ? 'Ölçü kaydı güncellendi.' : 'Ölçü kaydedildi.',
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
                    _isEditing ? 'Ölçüyü Düzenle' : 'Bel & Basen Ölçüsü Ekle',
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
              InkWell(
                onTap: _pickDate,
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
                        Icons.calendar_today_rounded,
                        size: 17,
                        color: AppColors.accentOrangeSoft,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        formatDateTr(_timestamp),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _waistCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Bel (cm)',
                        hintText: 'Örn: 84,5',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _hipCtrl,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Basen (cm)',
                        hintText: 'Örn: 102',
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Not (opsiyonel)',
                  hintText: 'Örn: Mezura ile sabah ölçümü...',
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: _isSaving ? null : _save,
                icon: const Icon(Icons.check_rounded),
                label: Text(_isEditing ? 'Güncelle' : 'Ölçüyü Kaydet'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
