import 'dart:convert';

const List<String> kCommonSideEffects = [
  'Mide bulantısı',
  'Yorgunluk',
  'Baş ağrısı',
  'İştah kaybı',
  'Reflü / Mide yanması',
  'Kabızlık',
  'İshal',
  'Baş dönmesi',
  'Enjeksiyon yerinde hassasiyet',
];

class SideEffectLog {
  const SideEffectLog({
    this.id,
    required this.timestamp,
    required this.symptoms,
    required this.severity,
    this.doseMg,
    this.note,
    required this.createdAt,
  });

  final int? id;
  final DateTime timestamp;
  final List<String> symptoms;
  final int severity; // 1 (Çok hafif) .. 5 (Şiddetli)
  final double? doseMg;
  final String? note;
  final DateTime createdAt;

  SideEffectLog copyWith({
    int? id,
    DateTime? timestamp,
    List<String>? symptoms,
    int? severity,
    double? doseMg,
    bool clearDoseMg = false,
    String? note,
    bool clearNote = false,
    DateTime? createdAt,
  }) {
    return SideEffectLog(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      symptoms: symptoms ?? this.symptoms,
      severity: severity ?? this.severity,
      doseMg: clearDoseMg ? null : (doseMg ?? this.doseMg),
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'symptoms_json': jsonEncode(symptoms),
      'severity': severity.clamp(1, 5),
      'dose_mg': doseMg,
      'note': note,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory SideEffectLog.fromMap(Map<String, Object?> map) {
    final decoded = jsonDecode(map['symptoms_json'] as String) as List<dynamic>;
    return SideEffectLog(
      id: map['id'] as int?,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      symptoms: decoded.map((e) => e.toString()).toList(),
      severity: (map['severity'] as int).clamp(1, 5),
      doseMg: (map['dose_mg'] as num?)?.toDouble(),
      note: map['note'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'symptoms': symptoms,
        'severity': severity,
        'doseMg': doseMg,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SideEffectLog.fromJson(Map<String, dynamic> json) {
    return SideEffectLog(
      id: json['id'] as int?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      symptoms: (json['symptoms'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
      severity: ((json['severity'] as int?) ?? 1).clamp(1, 5),
      doseMg: (json['doseMg'] as num?)?.toDouble(),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
