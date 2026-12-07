class RoutineExercise {
  final String name;
  final int defaultSets;
  final int defaultReps;

  const RoutineExercise({
    required this.name,
    this.defaultSets = 3,
    this.defaultReps = 10,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'defaultSets': defaultSets,
      'defaultReps': defaultReps,
    };
  }

  factory RoutineExercise.fromMap(Map<String, dynamic> map) {
    return RoutineExercise(
      name: map['name'] as String? ?? '',
      defaultSets: (map['defaultSets'] as num?)?.toInt() ?? 3,
      defaultReps: (map['defaultReps'] as num?)?.toInt() ?? 10,
    );
  }
}

class Routine {
  final String id;
  final String userId;
  final String name;
  final String description;
  final List<RoutineExercise> exercises;
  final DateTime createdAt;

  const Routine({
    required this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.exercises,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'description': description,
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Routine.fromMap(String id, Map<String, dynamic> map) {
    final rawExercises = map['exercises'] as List<dynamic>? ?? [];
    return Routine(
      id: id,
      userId: map['userId'] as String? ?? '',
      name: map['name'] as String? ?? '',
      description: map['description'] as String? ?? '',
      exercises: rawExercises
          .map((e) => RoutineExercise.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}
