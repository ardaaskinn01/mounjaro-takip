import 'package:flutter/material.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/injection_log.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.controller,
    this.onOpenQuickBackfillAfter,
  });

  final AppDataController controller;
  final VoidCallback? onOpenQuickBackfillAfter;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _startWeightCtrl = TextEditingController();
  final _currentWeightCtrl = TextEditingController();
  final _targetWeightCtrl = TextEditingController();
  final _heightCtrl = TextEditingController();

  double _selectedDose = 2.5;
  int _selectedWeekday = DateTime.sunday;
  TimeOfDay _selectedTime = const TimeOfDay(hour: 20, minute: 0);
  bool _isSaving = false;

  @override
  void dispose() {
    _startWeightCtrl.dispose();
    _currentWeightCtrl.dispose();
    _targetWeightCtrl.dispose();
    _heightCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      helpText: 'Enjeksiyon Saatini Seç',
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _submit({bool openBackfill = false}) async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    final startW = parseDecimalTr(_startWeightCtrl.text)!;
    final currentW = parseDecimalTr(_currentWeightCtrl.text)!;
    final targetW = parseDecimalTr(_targetWeightCtrl.text)!;
    final height = parseDecimalTr(_heightCtrl.text);

    await widget.controller.completeOnboarding(
      startingWeightKg: startW,
      currentWeightKg: currentW,
      targetWeightKg: targetW,
      heightCm: height,
      currentDoseMg: _selectedDose,
      preferredWeekday: _selectedWeekday,
      preferredHour: _selectedTime.hour,
      preferredMinute: _selectedTime.minute,
    );

    if (mounted) {
      setState(() => _isSaving = false);
      if (openBackfill) {
        widget.onOpenQuickBackfillAfter?.call();
      }
    }
  }

  String? _validateWeight(String? value, String fieldName) {
    final parsed = parseDecimalTr(value);
    if (parsed == null || parsed < 25 || parsed > 350) {
      return 'Geçerli bir $fieldName gir (25 - 350 kg)';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 36),
              children: [
                Center(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.accentOrange.withValues(alpha: 0.35),
                          blurRadius: 24,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Image.asset(
                        'assets/logo2.jpg',
                        width: 84,
                        height: 84,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Mounjaro Takip\'e Hoş Geldin',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Tüm verilerin yalnızca bu cihazda güvenle saklanır.\nBaşlamak için temel bilgilerini girelim.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Kilo ve Boy Bilgilerin',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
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
                                hintText: 'Örn: 94,5',
                              ),
                              validator: (v) =>
                                  _validateWeight(v, 'başlangıç kilosu'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _currentWeightCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Güncel (kg)',
                                hintText: 'Örn: 78,2',
                              ),
                              validator: (v) =>
                                  _validateWeight(v, 'güncel kilo'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _targetWeightCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Hedef Kilo (kg)',
                                hintText: 'Örn: 65',
                              ),
                              validator: (v) =>
                                  _validateWeight(v, 'hedef kilo'),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _heightCtrl,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                decimal: true,
                              ),
                              decoration: const InputDecoration(
                                labelText: 'Boy (cm - ops.)',
                                hintText: 'Örn: 168',
                              ),
                              validator: (v) {
                                if (v == null || v.trim().isEmpty) return null;
                                final parsed = parseDecimalTr(v);
                                if (parsed == null ||
                                    parsed < 100 ||
                                    parsed > 240) {
                                  return '100 - 240 cm';
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Mevcut Mounjaro Dozun',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: kMounjaroDoses.map((dose) {
                          final selected = _selectedDose == dose;
                          return ChoiceChip(
                            label: Text(formatDoseMg(dose)),
                            selected: selected,
                            selectedColor: AppColors.accentOrange,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.06),
                            labelStyle: TextStyle(
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                              fontWeight:
                                  selected ? FontWeight.w700 : FontWeight.w500,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.accentOrange
                                  : AppColors.cardBorder,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedDose = dose),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 18),
                      const Text(
                        'Tercih Edilen Haftalık Enjeksiyon Günü & Saati',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: List.generate(7, (idx) {
                          final weekday = idx + 1;
                          final selected = _selectedWeekday == weekday;
                          return ChoiceChip(
                            label: Text(weekdayNameTr(weekday)),
                            selected: selected,
                            selectedColor: AppColors.accentOrange,
                            backgroundColor:
                                Colors.white.withValues(alpha: 0.06),
                            labelStyle: TextStyle(
                              fontSize: 12,
                              color: selected
                                  ? Colors.white
                                  : AppColors.textSecondary,
                            ),
                            side: BorderSide(
                              color: selected
                                  ? AppColors.accentOrange
                                  : AppColors.cardBorder,
                            ),
                            onSelected: (_) =>
                                setState(() => _selectedWeekday = weekday),
                          );
                        }),
                      ),
                      const SizedBox(height: 12),
                      InkWell(
                        onTap: _pickTime,
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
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
                                color: AppColors.accentOrangeSoft,
                              ),
                              const SizedBox(width: 12),
                              const Text(
                                'Enjeksiyon Saati',
                                style: TextStyle(color: AppColors.textSecondary),
                              ),
                              const Spacer(),
                              Text(
                                timeOfDayLabel(_selectedTime),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : () => _submit(),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.rocket_launch_rounded),
                  label: const Text('Kaydet ve Başla'),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed:
                      _isSaving ? null : () => _submit(openBackfill: true),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.positiveGreenLight,
                    side: BorderSide(
                      color: AppColors.positiveGreen.withValues(alpha: 0.45),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: const Icon(Icons.history_edu_rounded),
                  label: const Text('Kaydet ve 8 Aylık Eski Notları Gir'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
