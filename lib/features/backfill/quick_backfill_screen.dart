import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/body_measurement_log.dart';
import 'package:mounjaro/data/models/injection_log.dart';
import 'package:mounjaro/data/models/weight_log.dart';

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
  late double _selectedDoseMg;
  InjectionSite _selectedSite = InjectionSite.rightAbdomen;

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
    // 8 aylık eski notlar için başlangıçta bugünün saatiyle 1 hafta öncesini veya bugünü açar.
    _selectedDateTime = DateTime(
      now.year,
      now.month,
      now.day,
      profile?.preferredInjectionHour ?? 20,
      profile?.preferredInjectionMinute ?? 0,
    );
    _selectedDoseMg = widget.controller.latestInjection?.doseMg ??
        profile?.currentDoseMg ??
        2.5;
    if (widget.controller.latestInjection != null) {
      _selectedSite = widget.controller.latestInjection!.site.nextRecommended();
    }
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
    final shifted = _selectedDateTime.add(Duration(days: days));
    if (shifted.isAfter(DateTime.now().add(const Duration(days: 1)))) return;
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
          final saved = await widget.controller.addInjection(
            InjectionLog(
              timestamp: _selectedDateTime,
              doseMg: _selectedDoseMg,
              site: _selectedSite,
              note: note,
              createdAt: now,
            ),
          );
          _sessionEntries.insert(
            0,
            _SessionEntry(
              id: saved.id!,
              type: _BackfillType.injection,
              summary: '${formatDoseMg(_selectedDoseMg)} • ${_selectedSite.label}',
              dateLabel: formatDateTimeTr(_selectedDateTime),
            ),
          );
          // Doz hatırlanır, bölge bir sonrakine döner.
          _selectedSite = _selectedSite.nextRecommended();
          break;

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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kayıt eklendi! Tarih korundu, devam edebilirsin.'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _undoSessionEntry(_SessionEntry entry) async {
    switch (entry.type) {
      case _BackfillType.injection:
        await widget.controller.deleteInjection(entry.id);
        break;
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
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            const Text(
              'Tarih seçimi her kayıttan sonra korunur. Eski notlarını hafta hafta veya gün gün hızlıca ekleyebilirsin.',
              style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),

            // Kalıcı Tarih & Saat Kontrol Kartı
            GlassCard(
              gradient: AppGradients.heroCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: InkWell(
                          onTap: _pickDate,
                          child: Text(
                            formatDateTr(_selectedDateTime),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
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
                            color: Colors.black26,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            formatTimeHm(
                              _selectedDateTime.hour,
                              _selectedDateTime.minute,
                            ),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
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
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Checkbox(
                        value: _advanceWeekOnSave,
                        activeColor: AppColors.positiveGreen,
                        onChanged: (v) =>
                            setState(() => _advanceWeekOnSave = v ?? false),
                      ),
                      const Expanded(
                        child: Text(
                          'Kaydettikten sonra tarihi otomatik +7 gün ilerlet',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Kayıt Türü Seçici
            SegmentedButton<_BackfillType>(
              selected: {_activeType},
              onSelectionChanged: (set) =>
                  setState(() => _activeType = set.first),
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
                ButtonSegment(
                  value: _BackfillType.injection,
                  label: Text('Enjeksiyon'),
                  icon: Icon(Icons.vaccines_rounded, size: 18),
                ),
                ButtonSegment(
                  value: _BackfillType.weight,
                  label: Text('Kilo'),
                  icon: Icon(Icons.monitor_weight_rounded, size: 18),
                ),
                ButtonSegment(
                  value: _BackfillType.measurement,
                  label: Text('Bel & Basen'),
                  icon: Icon(Icons.straighten_rounded, size: 18),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Aktif Form Kartı
            GlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_activeType == _BackfillType.injection) ...[
                    const Text(
                      'Doz (mg) — Son seçim hatırlanır',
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
                        final selected = _selectedDoseMg == dose;
                        return ChoiceChip(
                          label: Text(formatDoseMg(dose)),
                          selected: selected,
                          selectedColor: AppColors.accentOrange,
                          backgroundColor: Colors.white.withValues(alpha: 0.06),
                          labelStyle: TextStyle(
                            color:
                                selected ? Colors.white : AppColors.textSecondary,
                          ),
                          onSelected: (_) {
                            HapticFeedback.selectionClick();
                            setState(() => _selectedDoseMg = dose);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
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
                        final selected = _selectedSite == site;
                        return ChoiceChip(
                          label: Text(site.label),
                          selected: selected,
                          selectedColor: AppColors.accentOrange,
                          backgroundColor: Colors.white.withValues(alpha: 0.06),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            color:
                                selected ? Colors.white : AppColors.textSecondary,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedSite = site),
                        );
                      }).toList(),
                    ),
                  ],
                  if (_activeType == _BackfillType.weight)
                    TextField(
                      controller: _weightCtrl,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Kilo (kg)',
                        hintText: 'Örn: 84,3',
                      ),
                    ),
                  if (_activeType == _BackfillType.measurement)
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
                              hintText: 'Örn: 88',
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
                              hintText: 'Örn: 104',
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
                      hintText: 'Eski notlarından bir detay...',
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
              const SizedBox(height: 22),
              Text(
                'Bu Oturumda Eklenenler (${_sessionEntries.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.positiveGreenLight,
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.summary,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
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
            color: Colors.black26,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white12),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}
