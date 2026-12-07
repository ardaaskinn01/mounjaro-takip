import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/weight_log.dart';
import 'package:mounjaro/features/backfill/widgets/weekly_injection_wizard.dart';

enum _BackfillType { injection, weight, measurement }

class _SessionEntry {
  const _SessionEntry({
    required this.id,
    required this.type,
    required this.summary,
    required this.dateLabel,
  });

  final int id;
  final _BackfillType type;
  final String summary;
  final String dateLabel;
}

class QuickBackfillScreen extends StatefulWidget {
  const QuickBackfillScreen({
    super.key,
    required this.controller,
  });

  final AppDataController controller;

  @override
  State<QuickBackfillScreen> createState() => _QuickBackfillScreenState();
}

class _QuickBackfillScreenState extends State<QuickBackfillScreen> {
  _BackfillType _activeType = _BackfillType.injection;
  late DateTime _selectedDateTime;

  final _weightCtrl = TextEditingController();
  final _waistCtrl = TextEditingController();
  final _hipCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();

  bool _advanceWeekOnSave = false;
  bool _isSaving = false;
  final List<_SessionEntry> _sessionEntries = [];

  @override
  void initState() {
    super.initState();
    final profile = widget.controller.profile;
    final now = DateTime.now();
    _selectedDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      profile?.preferredInjectionHour ?? 20,
      profile?.preferredInjectionMinute ?? 0,
    );
  }

  @override
  void dispose() {
    _weightCtrl.dispose();
    _waistCtrl.dispose();
    _hipCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _shiftDays(int days) {
    final now = DateTime.now();
    final shifted = _selectedDateTime.add(Duration(days: days));
    if (shifted.isAfter(now)) {
      setState(() => _selectedDateTime = now);
      return;
    }
    setState(() => _selectedDateTime = shifted);
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime.isAfter(now) ? now : _selectedDateTime,
      firstDate: DateTime(2020, 1, 1),
      lastDate: now,
      helpText: 'Geçmiş Tarih Seç',
    );
    if (picked != null) {
      setState(() {
        _selectedDateTime = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDateTime.hour,
          _selectedDateTime.minute,
        );
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
      helpText: 'Saat Seç',
    );
    if (picked != null) {
      setState(() {
        _selectedDateTime = DateTime(
          _selectedDateTime.year,
          _selectedDateTime.month,
          _selectedDateTime.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _saveCurrent() async {
    setState(() => _isSaving = true);
    final note = _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim();
    final now = DateTime.now();

    try {
      switch (_activeType) {
        case _BackfillType.injection:
          return;

        case _BackfillType.weight:
          final kg = parseDecimalTr(_weightCtrl.text);
          if (kg == null || kg < 25 || kg > 350) {
            _showError('Lütfen geçerli bir kilo gir (25 - 350 kg).');
            return;
          }
          final saved = await widget.controller.addWeight(
            WeightLog(
              timestamp: _selectedDateTime,
              weightKg: kg,
              note: note,
              createdAt: now,
            ),
          );
          _sessionEntries.insert(
            0,
            _SessionEntry(
              id: saved.id!,
              type: _BackfillType.weight,
              summary: '${formatDecimal(kg)} kg',
              dateLabel: formatDateTimeTr(_selectedDateTime),
            ),
          );
          _weightCtrl.clear();
          break;

        case _BackfillType.measurement:
          final waist = parseDecimalTr(_waistCtrl.text);
          final hip = parseDecimalTr(_hipCtrl.text);
          if (waist == null && hip == null) {
            _showError('En az bir ölçü (bel veya basen) girmelisin.');
            return;
          }
          final saved = await widget.controller.addMeasurement(
            BodyMeasurementLog(
              timestamp: _selectedDateTime,
              waistCm: waist,
              hipCm: hip,
              note: note,
              createdAt: now,
            ),
          );
          final parts = <String>[];
          if (waist != null) parts.add('Bel: ${formatDecimal(waist)} cm');
          if (hip != null) parts.add('Basen: ${formatDecimal(hip)} cm');
          _sessionEntries.insert(
            0,
            _SessionEntry(
              id: saved.id!,
              type: _BackfillType.measurement,
              summary: parts.join(' • '),
              dateLabel: formatDateTimeTr(_selectedDateTime),
            ),
          );
          _waistCtrl.clear();
          _hipCtrl.clear();
          break;
      }

      _noteCtrl.clear();
      if (_advanceWeekOnSave) {
        _shiftDays(7);
      }
      if (mounted) {
        HapticFeedback.mediumImpact();
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _undoSessionEntry(_SessionEntry entry) async {
    switch (entry.type) {
      case _BackfillType.injection:
        return;
      case _BackfillType.weight:
        await widget.controller.deleteWeight(entry.id);
        break;
      case _BackfillType.measurement:
        await widget.controller.deleteMeasurement(entry.id);
        break;
    }
    setState(() {
      _sessionEntries.removeWhere(
        (e) => e.id == entry.id && e.type == entry.type,
      );
    });
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.dangerCoral,
        content: Text(msg, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Geçmişten Hızlı Giriş'),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
              child: SizedBox(
                width: double.infinity,
                child: SegmentedButton<_BackfillType>(
                  selected: {_activeType},
                  onSelectionChanged: (set) =>
                      setState(() => _activeType = set.first),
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
                    ButtonSegment(
                      value: _BackfillType.injection,
                      label: Text('Enjeksiyon'),
                      icon: Icon(Icons.vaccines_rounded, size: 17),
                    ),
                    ButtonSegment(
                      value: _BackfillType.weight,
                      label: Text('Kilo'),
                      icon: Icon(Icons.monitor_weight_rounded, size: 17),
                    ),
                    ButtonSegment(
                      value: _BackfillType.measurement,
                      label: Text('Bel & Basen'),
                      icon: Icon(Icons.straighten_rounded, size: 17),
                    ),
                  ],
                ),
              ),
            ),
            if (_activeType == _BackfillType.injection)
              Expanded(
                child: WeeklyInjectionWizard(controller: widget.controller),
              )
            else
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  children: [
                    // Kalıcı Tarih & Saat Kontrol Kartı
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_month_rounded,
                                color: AppColors.positiveGreen,
                                size: 20,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: InkWell(
                                  onTap: _pickDate,
                                  child: Text(
                                    formatDateTr(_selectedDateTime),
                                    style: AppTextStyles.numeric(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                              InkWell(
                                onTap: _pickTime,
                                borderRadius: BorderRadius.circular(10),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.cardSurfaceElevated,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    formatTimeHm(
                                      _selectedDateTime.hour,
                                      _selectedDateTime.minute,
                                    ),
                                    style: AppTextStyles.numeric(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              _DateStepButton(
                                label: '-7 Gün',
                                onTap: () => _shiftDays(-7),
                              ),
                              const SizedBox(width: 8),
                              _DateStepButton(
                                label: '-1 Gün',
                                onTap: () => _shiftDays(-1),
                              ),
                              const SizedBox(width: 8),
                              _DateStepButton(
                                label: '+1 Gün',
                                onTap: () => _shiftDays(1),
                              ),
                              const SizedBox(width: 8),
                              _DateStepButton(
                                label: '+7 Gün',
                                onTap: () => _shiftDays(7),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Checkbox(
                                value: _advanceWeekOnSave,
                                activeColor: AppColors.positiveGreen,
                                checkColor: AppColors.background,
                                onChanged: (v) => setState(
                                  () => _advanceWeekOnSave = v ?? false,
                                ),
                              ),
                              const Expanded(
                                child: Text(
                                  'Kaydettikten sonra tarihi otomatik +7 gün ilerlet',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_activeType == _BackfillType.weight)
                            TextField(
                              controller: _weightCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Kilo (kg)',
                              ),
                            ),
                          if (_activeType == _BackfillType.measurement)
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _waistCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'Bel (cm)',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextField(
                                    controller: _hipCtrl,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: const InputDecoration(
                                      labelText: 'Basen (cm)',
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
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _isSaving ? null : _saveCurrent,
                            icon: const Icon(Icons.add_task_rounded),
                            label: const Text('Kaydet & Devam Et'),
                          ),
                        ],
                      ),
                    ),
                    if (_sessionEntries.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        'Bu Oturumda Eklenenler (${_sessionEntries.length})',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.positiveGreen,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ..._sessionEntries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: AppColors.positiveGreen,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry.summary,
                                        style: AppTextStyles.numeric(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Text(
                                        entry.dateLabel,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Geri Al',
                                  onPressed: () => _undoSessionEntry(entry),
                                  icon: const Icon(
                                    Icons.undo_rounded,
                                    color: AppColors.dangerCoral,
                                    size: 20,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DateStepButton extends StatelessWidget {
  const _DateStepButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.cardSurfaceElevated,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.cardBorder),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ),
    );
  }
}
