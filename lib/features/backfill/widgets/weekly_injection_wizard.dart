import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/injection_log.dart';

const List<double> _kWizardDoseOptions = [0.0, ...kMounjaroDoses];

class _WizardWeekSlot {
  _WizardWeekSlot({
    required this.weekNumber,
    required this.date,
    required this.selectedDoseMg,
    this.existingLog,
  });

  final int weekNumber;
  DateTime date;
  double selectedDoseMg; // 0.0 => o hafta enjeksiyon yapılmadı
  final InjectionLog? existingLog;

  bool get isDirty {
    if (existingLog == null) {
      return selectedDoseMg > 0;
    }
    return selectedDoseMg != existingLog!.doseMg ||
        date.year != existingLog!.timestamp.year ||
        date.month != existingLog!.timestamp.month ||
        date.day != existingLog!.timestamp.day;
  }
}

/// İlk başlama günü ve başlangıç dozunu seçtirip günümüze kadar 7 günlük
/// aralıklarla kaydırılabilir dropdown listesi oluşturan enjeksiyon sihirbazı.
class WeeklyInjectionWizard extends StatefulWidget {
  const WeeklyInjectionWizard({
    super.key,
    required this.controller,
  });

  final AppDataController controller;

  @override
  State<WeeklyInjectionWizard> createState() => _WeeklyInjectionWizardState();
}

class _WeeklyInjectionWizardState extends State<WeeklyInjectionWizard> {
  DateTime? _startDate;
  late double _initialDoseMg;
  bool _cascadeToFollowing = true;
  bool _isSaving = false;
  List<_WizardWeekSlot> _slots = [];

  @override
  void initState() {
    super.initState();
    final existingDesc = widget.controller.injections;
    final profile = widget.controller.profile;

    if (existingDesc.isNotEmpty) {
      // En eski kaydı bulup sihirbazı o günden bugüne otomatik aç.
      final earliest = existingDesc.reduce(
        (a, b) => a.timestamp.isBefore(b.timestamp) ? a : b,
      );
      _startDate = DateTime(
        earliest.timestamp.year,
        earliest.timestamp.month,
        earliest.timestamp.day,
        profile?.preferredInjectionHour ?? earliest.timestamp.hour,
        profile?.preferredInjectionMinute ?? earliest.timestamp.minute,
      );
      _initialDoseMg = earliest.doseMg;
      _rebuildSlots(fillUnmatchedWithInitial: false);
    } else {
      _initialDoseMg = profile?.currentDoseMg ?? 2.5;
    }
  }

  /// Seçilen başlangıç tarihinden bugüne kadar 7'şer gün ilerleyen satırları oluşturur
  /// ve veritabanındaki mevcut kayıtları en yakın haftaya eşleştirir.
  void _rebuildSlots({required bool fillUnmatchedWithInitial}) {
    final start = _startDate;
    if (start == null) {
      _slots = [];
      return;
    }

    final now = DateTime.now();
    final todayEnd = DateTime(now.year, now.month, now.day, 23, 59, 59);
    final availableLogs = List<InjectionLog>.from(widget.controller.injections)
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
    final usedLogIds = <int>{};

    final slots = <_WizardWeekSlot>[];
    var cursor = start;
    var weekNum = 1;

    while (!cursor.isAfter(todayEnd) && weekNum <= 260) {
      // Bu haftanın ±3 gün çevresinde kayıtlı bir enjeksiyon var mı?
      InjectionLog? matched;
      int bestDiffMinutes = 999999;
      for (final log in availableLogs) {
        if (log.id != null && usedLogIds.contains(log.id)) continue;
        final diffDays = log.timestamp.difference(cursor).inDays.abs();
        if (diffDays <= 3) {
          final diffMin = log.timestamp.difference(cursor).inMinutes.abs();
          if (diffMin < bestDiffMinutes) {
            bestDiffMinutes = diffMin;
            matched = log;
          }
        }
      }

      if (matched != null && matched.id != null) {
        usedLogIds.add(matched.id!);
      }

      slots.add(
        _WizardWeekSlot(
          weekNumber: weekNum,
          date: matched?.timestamp ?? cursor,
          selectedDoseMg: matched != null
              ? matched.doseMg
              : (fillUnmatchedWithInitial ? _initialDoseMg : 0.0),
          existingLog: matched,
        ),
      );

      cursor = cursor.add(const Duration(days: 7));
      weekNum++;
    }

    _slots = slots;
  }

  Future<void> _pickStartDate() async {
    final now = DateTime.now();
    final profile = widget.controller.profile;
    final defaultInitial = _startDate ??
        now.subtract(const Duration(days: 28));

    final picked = await showDatePicker(
      context: context,
      initialDate: defaultInitial.isAfter(now) ? now : defaultInitial,
      firstDate: DateTime(2020, 1, 1),
      lastDate: now,
      helpText: 'İlk Enjeksiyon Günü',
    );
    if (picked == null) return;

    final isFirstSelection = _startDate == null;
    setState(() {
      _startDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        profile?.preferredInjectionHour ?? 20,
        profile?.preferredInjectionMinute ?? 0,
      );
      _rebuildSlots(
        fillUnmatchedWithInitial:
            isFirstSelection && widget.controller.injections.isEmpty,
      );
    });
  }

  Future<void> _pickSlotDate(int index) async {
    final slot = _slots[index];
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: slot.date.isAfter(now) ? now : slot.date,
      firstDate: DateTime(2020, 1, 1),
      lastDate: now,
      helpText: '${slot.weekNumber}. Hafta Tarihi',
    );
    if (picked == null) return;

    setState(() {
      slot.date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        slot.date.hour,
        slot.date.minute,
      );
    });
  }

  void _onDoseChanged(int index, double newDose) {
    HapticFeedback.selectionClick();
    setState(() {
      _slots[index].selectedDoseMg = newDose;
      // 0 mg (Yapılmadı) seçimi yalnızca o haftayı etkiler;
      // pozitif doz seçimi "sonraki haftalara uygula" açıksa aşağıya doğru akar.
      if (_cascadeToFollowing && newDose > 0) {
        for (int i = index + 1; i < _slots.length; i++) {
          _slots[i].selectedDoseMg = newDose;
        }
      }
    });
  }

  void _fillEmptyWeeksWithInitialDose() {
    HapticFeedback.selectionClick();
    setState(() {
      for (final slot in _slots) {
        if (slot.existingLog == null && slot.selectedDoseMg == 0) {
          slot.selectedDoseMg = _initialDoseMg;
        }
      }
    });
  }

  int get _pendingChangeCount => _slots.where((s) => s.isDirty).length;

  int get _activeWeekCount => _slots.where((s) => s.selectedDoseMg > 0).length;

  Future<void> _saveAll() async {
    if (_isSaving || _pendingChangeCount == 0) return;
    setState(() => _isSaving = true);

    try {
      final now = DateTime.now();
      final toInsert = <InjectionLog>[];
      final toUpdate = <InjectionLog>[];
      final toDeleteIds = <int>[];

      for (int i = 0; i < _slots.length; i++) {
        final slot = _slots[i];
        if (!slot.isDirty) continue;

        final existing = slot.existingLog;
        if (existing == null && slot.selectedDoseMg > 0) {
          toInsert.add(
            InjectionLog(
              timestamp: slot.date,
              doseMg: slot.selectedDoseMg,
              site: InjectionSite.values[i % InjectionSite.values.length],
              createdAt: now,
            ),
          );
        } else if (existing != null && slot.selectedDoseMg == 0) {
          if (existing.id != null) {
            toDeleteIds.add(existing.id!);
          }
        } else if (existing != null && slot.selectedDoseMg > 0) {
          toUpdate.add(
            existing.copyWith(
              timestamp: slot.date,
              doseMg: slot.selectedDoseMg,
            ),
          );
        }
      }

      await widget.controller.syncWizardInjections(
        toInsert: toInsert,
        toUpdate: toUpdate,
        toDeleteIds: toDeleteIds,
      );

      if (mounted) {
        HapticFeedback.mediumImpact();
        setState(() {
          _rebuildSlots(fillUnmatchedWithInitial: false);
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Haftalık liste kaydedildi (${toInsert.length} eklendi, ${toUpdate.length} güncellendi, ${toDeleteIds.length} kaldırıldı).',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String _formatSlotDate(DateTime dt) {
    return DateFormat('d MMM y, E', 'tr_TR').format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _pendingChangeCount;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
          child: GlassCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: InkWell(
                        onTap: _pickStartDate,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.cardSurfaceElevated,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _startDate == null
                                  ? AppColors.positiveGreen
                                  : AppColors.cardBorder,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'İlk Başlama Günü',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      _startDate != null
                                          ? formatShortDateTr(_startDate!)
                                          : 'Tarih seç',
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.numeric(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: _startDate != null
                                            ? AppColors.textPrimary
                                            : AppColors.positiveGreen,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.calendar_today_rounded,
                                    size: 15,
                                    color: AppColors.positiveGreen,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cardSurfaceElevated,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.cardBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Başlangıç Dozu',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted,
                              ),
                            ),
                            DropdownButtonHideUnderline(
                              child: DropdownButton<double>(
                                value: _initialDoseMg,
                                isExpanded: true,
                                isDense: true,
                                dropdownColor: AppColors.cardSurfaceElevated,
                                style: AppTextStyles.numeric(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                                items: kMounjaroDoses
                                    .map(
                                      (d) => DropdownMenuItem<double>(
                                        value: d,
                                        child: Text(formatDoseMg(d)),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  if (val == null) return;
                                  setState(() {
                                    _initialDoseMg = val;
                                    if (_slots.isNotEmpty &&
                                        widget.controller.injections.isEmpty) {
                                      for (final s in _slots) {
                                        s.selectedDoseMg = val;
                                      }
                                    }
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                if (_slots.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => setState(
                            () => _cascadeToFollowing = !_cascadeToFollowing,
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 22,
                                height: 22,
                                child: Checkbox(
                                  value: _cascadeToFollowing,
                                  activeColor: AppColors.positiveGreen,
                                  checkColor: AppColors.background,
                                  onChanged: (v) => setState(
                                    () => _cascadeToFollowing = v ?? true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Doz değişince sonraki haftalara uygula',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (_slots.any(
                        (s) => s.existingLog == null && s.selectedDoseMg == 0,
                      ))
                        TextButton(
                          onPressed: _fillEmptyWeeksWithInitialDose,
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: const Size(0, 28),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          child: const Text(
                            'Boşları Doldur',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.positiveGreen,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        if (_startDate == null)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Center(
                child: GlassCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome_rounded,
                        size: 34,
                        color: AppColors.positiveGreen,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Haftalık Enjeksiyon Sihirbazı',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Mounjaro\'ya ilk başladığın günü ve dozu seç. O günden bugüne 7\'şer günlük tüm tarihler otomatik listelensin; yapmadığın haftaları 0 mg seçerek tek seferde kaydet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _pickStartDate,
                        icon: const Icon(Icons.calendar_month_rounded, size: 18),
                        label: const Text('İlk Başlama Gününü Seç'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Row(
              children: [
                Text(
                  '${_slots.length} hafta • $_activeWeekCount enjeksiyon',
                  style: AppTextStyles.numeric(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Spacer(),
                Text(
                  '0 mg = Yapılmadı',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              itemCount: _slots.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final slot = _slots[index];
                final isSkipped = slot.selectedDoseMg == 0;
                final isSaved = slot.existingLog != null && !slot.isDirty;

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: slot.isDirty
                          ? AppColors.positiveGreen.withValues(alpha: 0.55)
                          : AppColors.cardBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 44,
                        child: Text(
                          '${slot.weekNumber}. Hf',
                          style: AppTextStyles.numeric(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: isSkipped
                                ? AppColors.textMuted
                                : AppColors.positiveGreen,
                          ),
                        ),
                      ),
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickSlotDate(index),
                          borderRadius: BorderRadius.circular(8),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _formatSlotDate(slot.date),
                                  style: AppTextStyles.numeric(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: isSkipped
                                        ? AppColors.textMuted
                                        : AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 1),
                                Text(
                                  slot.isDirty
                                      ? 'Kaydedilmedi'
                                      : (isSaved
                                          ? 'Kayıtlı'
                                          : 'Yapılmadı'),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: slot.isDirty
                                        ? AppColors.warningAmber
                                        : (isSaved
                                            ? AppColors.positiveGreen
                                            : AppColors.textMuted),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: AppColors.cardSurfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSkipped
                                ? AppColors.cardBorder
                                : AppColors.positiveGreen
                                    .withValues(alpha: 0.35),
                          ),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<double>(
                            value: slot.selectedDoseMg,
                            dropdownColor: AppColors.cardSurfaceElevated,
                            style: AppTextStyles.numeric(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: isSkipped
                                  ? AppColors.textMuted
                                  : AppColors.textPrimary,
                            ),
                            items: _kWizardDoseOptions.map((dose) {
                              final label = dose == 0
                                  ? '0 mg (Yapılmadı)'
                                  : formatDoseMg(dose);
                              return DropdownMenuItem<double>(
                                value: dose,
                                child: Text(
                                  label,
                                  style: AppTextStyles.numeric(
                                    fontSize: 13,
                                    fontWeight: dose == 0
                                        ? FontWeight.w500
                                        : FontWeight.w700,
                                    color: dose == 0
                                        ? AppColors.textMuted
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              );
                            }).toList(),
                            onChanged: (val) {
                              if (val != null) _onDoseChanged(index, val);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
              decoration: const BoxDecoration(
                color: AppColors.navBarSurface,
                border: Border(top: BorderSide(color: AppColors.cardBorder)),
              ),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed:
                      (_isSaving || pendingCount == 0) ? null : _saveAll,
                  child: _isSaving
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.background,
                          ),
                        )
                      : Text(
                          pendingCount > 0
                              ? 'Değişiklikleri Kaydet ($pendingCount)'
                              : 'Tüm Haftalar Güncel',
                        ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
