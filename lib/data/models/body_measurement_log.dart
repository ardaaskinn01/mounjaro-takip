class BodyMeasurementLog {
  const BodyMeasurementLog({
    this.id,
    required this.timestamp,
    this.waistCm,
    this.hipCm,
    this.note,
    required this.createdAt,
  });

  final int? id;
  final DateTime timestamp;
  final double? waistCm;
  final double? hipCm;
  final String? note;
  final DateTime createdAt;

  BodyMeasurementLog copyWith({
    int? id,
    DateTime? timestamp,
    double? waistCm,
    bool clearWaist = false,
    double? hipCm,
    bool clearHip = false,
    String? note,
    bool clearNote = false,
    DateTime? createdAt,
  }) {
    return BodyMeasurementLog(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      waistCm: clearWaist ? null : (waistCm ?? this.waistCm),
      hipCm: clearHip ? null : (hipCm ?? this.hipCm),
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'waist_cm': waistCm,
      'hip_cm': hipCm,
      'note': note,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory BodyMeasurementLog.fromMap(Map<String, Object?> map) {
    return BodyMeasurementLog(
      id: map['id'] as int?,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      waistCm: (map['waist_cm'] as num?)?.toDouble(),
      hipCm: (map['hip_cm'] as num?)?.toDouble(),
      note: map['note'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'waistCm': waistCm,
        'hipCm': hipCm,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory BodyMeasurementLog.fromJson(Map<String, dynamic> json) {
    return BodyMeasurementLog(
      id: json['id'] as int?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      waistCm: (json['waistCm'] as num?)?.toDouble(),
      hipCm: (json['hipCm'] as num?)?.toDouble(),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
