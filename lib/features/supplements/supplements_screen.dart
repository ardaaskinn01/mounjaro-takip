import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mounjaro/core/state/app_data_controller.dart';
import 'package:mounjaro/core/theme/app_theme.dart';
import 'package:mounjaro/core/utils/formatters.dart';
import 'package:mounjaro/core/widgets/empty_state_card.dart';
import 'package:mounjaro/core/widgets/gradient_scaffold.dart';
import 'package:mounjaro/data/models/supplement_reminder.dart';

class SupplementsScreen extends StatelessWidget {
  const SupplementsScreen({
    super.key,
    required this.controller,
  });

  final AppDataController controller;

  Future<void> _openForm(
    BuildContext context, {
    SupplementReminder? initial,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SupplementFormSheet(
        controller: controller,
        initial: initial,
      ),
    );
  }

  Future<bool> _confirmDelete(BuildContext context, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardSurface,
        title: const Text('Takviyeyi Sil'),
        content: Text('$name hatırlatıcısını silmek istediğine emin misin?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.dangerCoral),
            child: const Text('Sil'),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          title: const Text('Takviye Hatırlatıcıları'),
        ),
        body: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final items = controller.supplements;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                ElevatedButton.icon(
                  onPressed: () => _openForm(context),
                  icon: const Icon(Icons.add_rounded, size: 19),
                  label: const Text('Takviye Ekle'),
                ),
                const SizedBox(height: 16),
                if (items.isEmpty)
                  EmptyStateCard(
                    icon: Icons.medication_outlined,
                    title: 'Henüz takviye hatırlatıcısı yok',
                    subtitle:
                        'D Vitamini, Demir, B12 veya Magnezyum gibi takviyelerini sıklığına göre ekleyip bildirim alabilirsin.',
                    primaryActionLabel: 'Takviye Ekle',
                    onPrimaryAction: () => _openForm(context),
                  )
                else
                  ...items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Dismissible(
                        key: ValueKey('supp_${item.id}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: AppColors.dangerCoral.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(
                            Icons.delete_outline_rounded,
                            color: AppColors.dangerCoral,
                          ),
                        ),
                        confirmDismiss: (_) =>
                            _confirmDelete(context, item.name),
                        onDismissed: (_) {
                          if (item.id != null) {
                            controller.deleteSupplement(item.id!);
                          }
                        },
                        child: InkWell(
                          onTap: () => _openForm(context, initial: item),
                          borderRadius: BorderRadius.circular(16),
                          child: GlassCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.name,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: item.enabled
                                              ? AppColors.textPrimary
                                              : AppColors.textMuted,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        '${item.frequency.label} • ${formatTimeHm(item.hour, item.minute)}',
                                        style: AppTextStyles.numeric(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      if (item.note != null &&
                                          item.note!.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          item.note!,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: item.enabled,
                                  activeColor: AppColors.accentPink,
                                  onChanged: (val) => controller.updateSupplement(
                                    item.copyWith(enabled: val),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SupplementFormSheet extends StatefulWidget {
  const _SupplementFormSheet({
    required this.controller,
    this.initial,
  });

  final AppDataController controller;
  final SupplementReminder? initial;

  @override
  State<_SupplementFormSheet> createState() => _SupplementFormSheetState();
}

class _SupplementFormSheetState extends State<_SupplementFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _noteCtrl;
  late SupplementFrequency _frequency;
  late TimeOfDay _time;
  bool _isSaving = false;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _nameCtrl = TextEditingController(text: initial?.name ?? '');
    _noteCtrl = TextEditingController(text: initial?.note ?? '');
    _frequency = initial?.frequency ?? SupplementFrequency.daily;
    _time = TimeOfDay(
      hour: initial?.hour ?? 9,
      minute: initial?.minute ?? 0,
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  void _applyPreset(SupplementPreset preset) {
    HapticFeedback.selectionClick();
    setState(() {
      _nameCtrl.text = preset.name;
      _frequency = preset.defaultFrequency;
      _time = TimeOfDay(hour: preset.defaultHour, minute: preset.defaultMinute);
    });
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time,
      helpText: 'Takviye Saati',
    );
    if (picked != null) {
      setState(() => _time = picked);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);

    final name = _nameCtrl.text.trim();
    final note = _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim();

    if (_isEditing) {
      await widget.controller.updateSupplement(
        widget.initial!.copyWith(
          name: name,
          frequency: _frequency,
          hour: _time.hour,
          minute: _time.minute,
          note: note,
          clearNote: note == null,
        ),
      );
    } else {
      await widget.controller.addSupplement(
        SupplementReminder(
          name: name,
          frequency: _frequency,
          hour: _time.hour,
          minute: _time.minute,
          note: note,
          createdAt: DateTime.now(),
        ),
      );
    }

    if (mounted) {
      HapticFeedback.mediumImpact();
      Navigator.of(context).pop();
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
                    Text(
                      _isEditing ? 'Takviyeyi Düzenle' : 'Takviye Ekle',
                      style: const TextStyle(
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
                if (!_isEditing) ...[
                  const SizedBox(height: 8),
                  const Text(
                    'Hızlı Seçim (Varsayılan Sıklıkla)',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: kSupplementPresets.map((preset) {
                      final selected = _nameCtrl.text == preset.name;
                      return ChoiceChip(
                        label: Text(preset.name),
                        selected: selected,
                        selectedColor: AppColors.accentPink,
                        backgroundColor: AppColors.cardSurfaceElevated,
                        labelStyle: TextStyle(
                          fontSize: 12,
                          color: selected
                              ? Colors.white
                              : AppColors.textSecondary,
                          fontWeight:
                              selected ? FontWeight.w700 : FontWeight.w500,
                        ),
                        side: BorderSide(
                          color: selected
                              ? AppColors.accentPink
                              : AppColors.cardBorder,
                        ),
                        onSelected: (_) => _applyPreset(preset),
                      );
                    }).toList(),
                  ),
                ],
                const SizedBox(height: 14),
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Takviye Adı',
                  ),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Takviye adı girmelisin';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<SupplementFrequency>(
                  value: _frequency,
                  dropdownColor: AppColors.cardSurfaceElevated,
                  decoration: const InputDecoration(
                    labelText: 'Kullanım Sıklığı',
                  ),
                  items: SupplementFrequency.values
                      .map(
                        (f) => DropdownMenuItem<SupplementFrequency>(
                          value: f,
                          child: Text(f.label),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _frequency = val);
                  },
                ),
                const SizedBox(height: 12),
                InkWell(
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
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.schedule_rounded,
                          size: 18,
                          color: AppColors.accentPink,
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Hatırlatma Saati',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        const Spacer(),
                        Text(
                          timeOfDayLabel(_time),
                          style: AppTextStyles.numeric(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _noteCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Not (opsiyonel)',
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: Text(_isEditing ? 'Güncelle' : 'Hatırlatıcıyı Kaydet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
