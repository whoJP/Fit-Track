class BodyMeasurement {
  final String id;
  final String userId;
  final DateTime date;
  final double weightKg;
  final double? waistCm;
  final double? chestCm;
  final double? armsCm;
  final double? hipsCm;
  final String notes;

  const BodyMeasurement({
    required this.id,
    required this.userId,
    required this.date,
    required this.weightKg,
    this.waistCm,
    this.chestCm,
    this.armsCm,
    this.hipsCm,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'date': date.toIso8601String(),
      'weightKg': weightKg,
      'waistCm': waistCm,
      'chestCm': chestCm,
      'armsCm': armsCm,
      'hipsCm': hipsCm,
      'notes': notes,
    };
  }

  factory BodyMeasurement.fromMap(String id, Map<String, dynamic> map) {
    return BodyMeasurement(
      id: id,
      userId: map['userId'] as String? ?? '',
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 0,
      waistCm: (map['waistCm'] as num?)?.toDouble(),
      chestCm: (map['chestCm'] as num?)?.toDouble(),
      armsCm: (map['armsCm'] as num?)?.toDouble(),
      hipsCm: (map['hipsCm'] as num?)?.toDouble(),
      notes: map['notes'] as String? ?? '',
    );
  }
}
