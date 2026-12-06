class WeightLog {
  const WeightLog({
    this.id,
    required this.timestamp,
    required this.weightKg,
    this.note,
    required this.createdAt,
  });

  final int? id;
  final DateTime timestamp;
  final double weightKg;
  final String? note;
  final DateTime createdAt;

  WeightLog copyWith({
    int? id,
    DateTime? timestamp,
    double? weightKg,
    String? note,
    bool clearNote = false,
    DateTime? createdAt,
  }) {
    return WeightLog(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      weightKg: weightKg ?? this.weightKg,
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'weight_kg': weightKg,
      'note': note,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory WeightLog.fromMap(Map<String, Object?> map) {
    return WeightLog(
      id: map['id'] as int?,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      weightKg: (map['weight_kg'] as num).toDouble(),
      note: map['note'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'weightKg': weightKg,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory WeightLog.fromJson(Map<String, dynamic> json) {
    return WeightLog(
      id: json['id'] as int?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      weightKg: (json['weightKg'] as num).toDouble(),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
