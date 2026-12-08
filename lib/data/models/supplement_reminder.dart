enum SupplementFrequency {
  daily('daily', 'Her gün', 1),
  everyOtherDay('every_other_day', '2 günde bir (Gün aşırı)', 2),
  everyThreeDays('every_three_days', '3 günde bir', 3),
  twiceAWeek('twice_a_week', 'Haftada 2 kez', 3),
  weekly('weekly', 'Haftada 1 kez', 7);

  const SupplementFrequency(this.key, this.label, this.intervalDays);

  final String key;
  final String label;
  final int intervalDays;

  static SupplementFrequency fromKey(String key) {
    return SupplementFrequency.values.firstWhere(
      (f) => f.key == key,
      orElse: () => SupplementFrequency.daily,
    );
  }
}

class SupplementPreset {
  const SupplementPreset({
    required this.name,
    required this.defaultFrequency,
    required this.defaultHour,
    required this.defaultMinute,
  });

  final String name;
  final SupplementFrequency defaultFrequency;
  final int defaultHour;
  final int defaultMinute;
}

const List<SupplementPreset> kSupplementPresets = [
  SupplementPreset(
    name: 'D Vitamini',
    defaultFrequency: SupplementFrequency.daily,
    defaultHour: 9,
    defaultMinute: 0,
  ),
  SupplementPreset(
    name: 'Demir',
    defaultFrequency: SupplementFrequency.everyOtherDay,
    defaultHour: 10,
    defaultMinute: 0,
  ),
  SupplementPreset(
    name: 'B12 Vitamini',
    defaultFrequency: SupplementFrequency.daily,
    defaultHour: 9,
    defaultMinute: 0,
  ),
  SupplementPreset(
    name: 'Magnezyum',
    defaultFrequency: SupplementFrequency.daily,
    defaultHour: 21,
    defaultMinute: 0,
  ),
  SupplementPreset(
    name: 'Multivitamin',
    defaultFrequency: SupplementFrequency.daily,
    defaultHour: 9,
    defaultMinute: 0,
  ),
  SupplementPreset(
    name: 'Omega-3',
    defaultFrequency: SupplementFrequency.daily,
    defaultHour: 13,
    defaultMinute: 0,
  ),
  SupplementPreset(
    name: 'Kalsiyum',
    defaultFrequency: SupplementFrequency.daily,
    defaultHour: 13,
    defaultMinute: 0,
  ),
  SupplementPreset(
    name: 'Kolajen / Protein',
    defaultFrequency: SupplementFrequency.daily,
    defaultHour: 10,
    defaultMinute: 0,
  ),
];

class SupplementReminder {
  const SupplementReminder({
    this.id,
    required this.name,
    required this.frequency,
    required this.hour,
    required this.minute,
    this.enabled = true,
    this.note,
    required this.createdAt,
  });

  final int? id;
  final String name;
  final SupplementFrequency frequency;
  final int hour;
  final int minute;
  final bool enabled;
  final String? note;
  final DateTime createdAt;

  SupplementReminder copyWith({
    int? id,
    String? name,
    SupplementFrequency? frequency,
    int? hour,
    int? minute,
    bool? enabled,
    String? note,
    bool clearNote = false,
    DateTime? createdAt,
  }) {
    return SupplementReminder(
      id: id ?? this.id,
      name: name ?? this.name,
      frequency: frequency ?? this.frequency,
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
      enabled: enabled ?? this.enabled,
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'frequency': frequency.key,
      'hour': hour,
      'minute': minute,
      'enabled': enabled ? 1 : 0,
      'note': note,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory SupplementReminder.fromMap(Map<String, Object?> map) {
    return SupplementReminder(
      id: map['id'] as int?,
      name: map['name'] as String,
      frequency: SupplementFrequency.fromKey(map['frequency'] as String),
      hour: map['hour'] as int,
      minute: map['minute'] as int,
      enabled: ((map['enabled'] as int?) ?? 1) == 1,
      note: map['note'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'frequency': frequency.key,
        'hour': hour,
        'minute': minute,
        'enabled': enabled,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SupplementReminder.fromJson(Map<String, dynamic> json) {
    return SupplementReminder(
      id: json['id'] as int?,
      name: json['name'] as String,
      frequency: SupplementFrequency.fromKey(json['frequency'] as String),
      hour: json['hour'] as int,
      minute: json['minute'] as int,
      enabled: (json['enabled'] as bool?) ?? true,
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
