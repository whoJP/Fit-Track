class SessionSet {
  final int reps;
  final double weightKg;

  const SessionSet({
    required this.reps,
    required this.weightKg,
  });

  Map<String, dynamic> toMap() {
    return {
      'reps': reps,
      'weightKg': weightKg,
    };
  }

  factory SessionSet.fromMap(Map<String, dynamic> map) {
    return SessionSet(
      reps: (map['reps'] as num?)?.toInt() ?? 0,
      weightKg: (map['weightKg'] as num?)?.toDouble() ?? 0,
    );
  }
}

class SessionExercise {
  final String name;
  final List<SessionSet> sets;

  const SessionExercise({
    required this.name,
    required this.sets,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'sets': sets.map((s) => s.toMap()).toList(),
    };
  }

  factory SessionExercise.fromMap(Map<String, dynamic> map) {
    final rawSets = map['sets'] as List<dynamic>? ?? [];
    return SessionExercise(
      name: map['name'] as String? ?? '',
      sets: rawSets
          .map((s) => SessionSet.fromMap(Map<String, dynamic>.from(s as Map)))
          .toList(),
    );
  }
}

class WorkoutSession {
  final String id;
  final String userId;
  final String routineId;
  final String routineName;
  final DateTime date;
  final List<SessionExercise> exercises;
  final String notes;

  const WorkoutSession({
    required this.id,
    required this.userId,
    required this.routineId,
    required this.routineName,
    required this.date,
    required this.exercises,
    this.notes = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'routineId': routineId,
      'routineName': routineName,
      'date': date.toIso8601String(),
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'notes': notes,
    };
  }

  factory WorkoutSession.fromMap(String id, Map<String, dynamic> map) {
    final rawExercises = map['exercises'] as List<dynamic>? ?? [];
    return WorkoutSession(
      id: id,
      userId: map['userId'] as String? ?? '',
      routineId: map['routineId'] as String? ?? '',
      routineName: map['routineName'] as String? ?? '',
      date: DateTime.tryParse(map['date'] as String? ?? '') ?? DateTime.now(),
      exercises: rawExercises
          .map((e) =>
              SessionExercise.fromMap(Map<String, dynamic>.from(e as Map)))
          .toList(),
      notes: map['notes'] as String? ?? '',
    );
  }
}
