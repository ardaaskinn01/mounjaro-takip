const List<double> kMounjaroDoses = [2.5, 5.0, 7.5, 10.0, 12.5, 15.0];

enum InjectionSite {
  rightAbdomen('right_abdomen', 'Karın (Sağ)'),
  leftAbdomen('left_abdomen', 'Karın (Sol)'),
  rightThigh('right_thigh', 'Uyluk (Sağ)'),
  leftThigh('left_thigh', 'Uyluk (Sol)'),
  rightArm('right_arm', 'Üst Kol (Sağ)'),
  leftArm('left_arm', 'Üst Kol (Sol)');

  const InjectionSite(this.key, this.label);

  final String key;
  final String label;

  static InjectionSite fromKey(String key) {
    return InjectionSite.values.firstWhere(
      (site) => site.key == key,
      orElse: () => InjectionSite.rightAbdomen,
    );
  }

  /// Tahrişi önlemek için bir sonraki önerilen enjeksiyon bölgesini döndürür.
  InjectionSite nextRecommended() {
    const order = InjectionSite.values;
    final nextIndex = (order.indexOf(this) + 1) % order.length;
    return order[nextIndex];
  }
}

class InjectionLog {
  const InjectionLog({
    this.id,
    required this.timestamp,
    required this.doseMg,
    required this.site,
    this.note,
    required this.createdAt,
  });

  final int? id;
  final DateTime timestamp;
  final double doseMg;
  final InjectionSite site;
  final String? note;
  final DateTime createdAt;

  InjectionLog copyWith({
    int? id,
    DateTime? timestamp,
    double? doseMg,
    InjectionSite? site,
    String? note,
    bool clearNote = false,
    DateTime? createdAt,
  }) {
    return InjectionLog(
      id: id ?? this.id,
      timestamp: timestamp ?? this.timestamp,
      doseMg: doseMg ?? this.doseMg,
      site: site ?? this.site,
      note: clearNote ? null : (note ?? this.note),
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'timestamp': timestamp.millisecondsSinceEpoch,
      'dose_mg': doseMg,
      'site': site.key,
      'note': note,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory InjectionLog.fromMap(Map<String, Object?> map) {
    return InjectionLog(
      id: map['id'] as int?,
      timestamp: DateTime.fromMillisecondsSinceEpoch(map['timestamp'] as int),
      doseMg: (map['dose_mg'] as num).toDouble(),
      site: InjectionSite.fromKey(map['site'] as String),
      note: map['note'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at'] as int),
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'doseMg': doseMg,
        'site': site.key,
        'note': note,
        'createdAt': createdAt.toIso8601String(),
      };

  factory InjectionLog.fromJson(Map<String, dynamic> json) {
    return InjectionLog(
      id: json['id'] as int?,
      timestamp: DateTime.parse(json['timestamp'] as String),
      doseMg: (json['doseMg'] as num).toDouble(),
      site: InjectionSite.fromKey(json['site'] as String),
      note: json['note'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
