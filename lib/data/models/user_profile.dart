class UserProfile {
  const UserProfile({
    this.id = 1,
    required this.startingWeightKg,
    required this.targetWeightKg,
    this.heightCm,
    this.currentDoseMg = 2.5,
    this.preferredInjectionWeekday = DateTime.sunday,
    this.preferredInjectionHour = 20,
    this.preferredInjectionMinute = 0,
    this.injectionIntervalDays = 7,
    this.reminderEnabled = true,
    this.reminderDayBeforeEnabled = true,
    this.remainingMg,
    required this.createdAt,
    required this.updatedAt,
  });

  final int id;
  final double startingWeightKg;
  final double targetWeightKg;
  final double? heightCm;
  final double currentDoseMg;
  final int preferredInjectionWeekday; // 1 (Pazartesi) .. 7 (Pazar)
  final int preferredInjectionHour;
  final int preferredInjectionMinute;
  final int injectionIntervalDays;
  final bool reminderEnabled;
  final bool reminderDayBeforeEnabled;
  final double? remainingMg;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile copyWith({
    int? id,
    double? startingWeightKg,
    double? targetWeightKg,
    double? heightCm,
    bool clearHeightCm = false,
    double? currentDoseMg,
    int? preferredInjectionWeekday,
    int? preferredInjectionHour,
    int? preferredInjectionMinute,
    int? injectionIntervalDays,
    bool? reminderEnabled,
    bool? reminderDayBeforeEnabled,
    double? remainingMg,
    bool clearRemainingMg = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      startingWeightKg: startingWeightKg ?? this.startingWeightKg,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      heightCm: clearHeightCm ? null : (heightCm ?? this.heightCm),
      currentDoseMg: currentDoseMg ?? this.currentDoseMg,
      preferredInjectionWeekday:
          preferredInjectionWeekday ?? this.preferredInjectionWeekday,
      preferredInjectionHour:
          preferredInjectionHour ?? this.preferredInjectionHour,
      preferredInjectionMinute:
          preferredInjectionMinute ?? this.preferredInjectionMinute,
      injectionIntervalDays:
          injectionIntervalDays ?? this.injectionIntervalDays,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderDayBeforeEnabled:
          reminderDayBeforeEnabled ?? this.reminderDayBeforeEnabled,
      remainingMg:
          clearRemainingMg ? null : (remainingMg ?? this.remainingMg),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'starting_weight_kg': startingWeightKg,
      'target_weight_kg': targetWeightKg,
      'height_cm': heightCm,
      'current_dose_mg': currentDoseMg,
      'preferred_injection_weekday': preferredInjectionWeekday,
      'preferred_injection_hour': preferredInjectionHour,
      'preferred_injection_minute': preferredInjectionMinute,
      'injection_interval_days': injectionIntervalDays,
      'reminder_enabled': reminderEnabled ? 1 : 0,
      'reminder_day_before_enabled': reminderDayBeforeEnabled ? 1 : 0,
      'remaining_mg': remainingMg,
      'created_at': createdAt.millisecondsSinceEpoch,
      'updated_at': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory UserProfile.fromMap(Map<String, Object?> map) {
    return UserProfile(
      id: (map['id'] as int?) ?? 1,
      startingWeightKg: (map['starting_weight_kg'] as num).toDouble(),
      targetWeightKg: (map['target_weight_kg'] as num).toDouble(),
      heightCm: (map['height_cm'] as num?)?.toDouble(),
      currentDoseMg: (map['current_dose_mg'] as num?)?.toDouble() ?? 2.5,
      preferredInjectionWeekday:
          (map['preferred_injection_weekday'] as int?) ?? DateTime.sunday,
      preferredInjectionHour: (map['preferred_injection_hour'] as int?) ?? 20,
      preferredInjectionMinute:
          (map['preferred_injection_minute'] as int?) ?? 0,
      injectionIntervalDays: (map['injection_interval_days'] as int?) ?? 7,
      reminderEnabled: ((map['reminder_enabled'] as int?) ?? 1) == 1,
      reminderDayBeforeEnabled:
          ((map['reminder_day_before_enabled'] as int?) ?? 1) == 1,
      remainingMg: (map['remaining_mg'] as num?)?.toDouble(),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updated_at'] as int),
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'startingWeightKg': startingWeightKg,
        'targetWeightKg': targetWeightKg,
        'heightCm': heightCm,
        'currentDoseMg': currentDoseMg,
        'preferredInjectionWeekday': preferredInjectionWeekday,
        'preferredInjectionHour': preferredInjectionHour,
        'preferredInjectionMinute': preferredInjectionMinute,
        'injectionIntervalDays': injectionIntervalDays,
        'reminderEnabled': reminderEnabled,
        'reminderDayBeforeEnabled': reminderDayBeforeEnabled,
        'remainingMg': remainingMg,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] as int?) ?? 1,
      startingWeightKg: (json['startingWeightKg'] as num).toDouble(),
      targetWeightKg: (json['targetWeightKg'] as num).toDouble(),
      heightCm: (json['heightCm'] as num?)?.toDouble(),
      currentDoseMg: (json['currentDoseMg'] as num?)?.toDouble() ?? 2.5,
      preferredInjectionWeekday:
          (json['preferredInjectionWeekday'] as int?) ?? DateTime.sunday,
      preferredInjectionHour: (json['preferredInjectionHour'] as int?) ?? 20,
      preferredInjectionMinute:
          (json['preferredInjectionMinute'] as int?) ?? 0,
      injectionIntervalDays: (json['injectionIntervalDays'] as int?) ?? 7,
      reminderEnabled: (json['reminderEnabled'] as bool?) ?? true,
      reminderDayBeforeEnabled:
          (json['reminderDayBeforeEnabled'] as bool?) ?? true,
      remainingMg: (json['remainingMg'] as num?)?.toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }
}
