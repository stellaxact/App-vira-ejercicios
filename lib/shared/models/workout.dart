class RoutineExercise {
  const RoutineExercise({
    required this.exerciseId,
    required this.sets,
    required this.reps,
    required this.restSeconds,
    this.weightKg,
    this.durationSeconds,
    this.notes,
  });

  final String exerciseId;
  final int sets;
  final int reps; // 0 if time-based
  final int restSeconds;
  final double? weightKg;
  final int? durationSeconds;
  final String? notes;

  RoutineExercise copyWith({
    int? sets,
    int? reps,
    int? restSeconds,
    double? weightKg,
    int? durationSeconds,
    String? notes,
  }) {
    return RoutineExercise(
      exerciseId: exerciseId,
      sets: sets ?? this.sets,
      reps: reps ?? this.reps,
      restSeconds: restSeconds ?? this.restSeconds,
      weightKg: weightKg ?? this.weightKg,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toMap() => {
    'exerciseId': exerciseId,
    'sets': sets,
    'reps': reps,
    'restSeconds': restSeconds,
    'weightKg': weightKg,
    'durationSeconds': durationSeconds,
    'notes': notes,
  };

  factory RoutineExercise.fromMap(Map<String, dynamic> map) => RoutineExercise(
    exerciseId: map['exerciseId'] as String,
    sets: (map['sets'] as num?)?.toInt() ?? 3,
    reps: (map['reps'] as num?)?.toInt() ?? 10,
    restSeconds: (map['restSeconds'] as num?)?.toInt() ?? 60,
    weightKg: (map['weightKg'] as num?)?.toDouble(),
    durationSeconds: (map['durationSeconds'] as num?)?.toInt(),
    notes: map['notes'] as String?,
  );
}

class WorkoutRoutine {
  const WorkoutRoutine({
    required this.id,
    required this.name,
    required this.description,
    required this.goal,
    required this.level,
    required this.durationMinutes,
    required this.equipment,
    required this.muscleGroups,
    required this.exercises,
    this.isPremium = false,
    this.isCustom = false,
  });

  final String id;
  final String name;
  final String description;
  final String goal;
  final String level;
  final int durationMinutes;
  final List<String> equipment;
  final List<String> muscleGroups;
  final List<RoutineExercise> exercises;
  final bool isPremium;
  final bool isCustom;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'goal': goal,
    'level': level,
    'durationMinutes': durationMinutes,
    'equipment': equipment,
    'muscleGroups': muscleGroups,
    'exercises': exercises.map((e) => e.toMap()).toList(),
    'isPremium': isPremium,
    'isCustom': isCustom,
  };

  factory WorkoutRoutine.fromMap(Map<String, dynamic> map) => WorkoutRoutine(
    id: map['id'] as String,
    name: map['name'] as String,
    description: (map['description'] as String?) ?? '',
    goal: (map['goal'] as String?) ?? 'General',
    level: (map['level'] as String?) ?? 'Principiante',
    durationMinutes: (map['durationMinutes'] as num?)?.toInt() ?? 30,
    equipment: (map['equipment'] as List?)?.cast<String>() ?? const [],
    muscleGroups: (map['muscleGroups'] as List?)?.cast<String>() ?? const [],
    exercises: ((map['exercises'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => RoutineExercise.fromMap(Map<String, dynamic>.from(e)))
        .toList(),
    isPremium: map['isPremium'] as bool? ?? false,
    isCustom: map['isCustom'] as bool? ?? false,
  );
}

class WorkoutSetLog {
  const WorkoutSetLog({
    required this.setNumber,
    required this.reps,
    this.weightKg,
    this.durationSeconds,
    this.completed = true,
  });
  final int setNumber;
  final int reps;
  final double? weightKg;
  final int? durationSeconds;
  final bool completed;

  Map<String, dynamic> toMap() => {
    'setNumber': setNumber,
    'reps': reps,
    'weightKg': weightKg,
    'durationSeconds': durationSeconds,
    'completed': completed,
  };
  factory WorkoutSetLog.fromMap(Map<String, dynamic> map) => WorkoutSetLog(
    setNumber: (map['setNumber'] as num?)?.toInt() ?? 1,
    reps: (map['reps'] as num?)?.toInt() ?? 0,
    weightKg: (map['weightKg'] as num?)?.toDouble(),
    durationSeconds: (map['durationSeconds'] as num?)?.toInt(),
    completed: map['completed'] as bool? ?? true,
  );
}

class WorkoutExerciseLog {
  const WorkoutExerciseLog({
    required this.exerciseId,
    required this.exerciseName,
    required this.sets,
  });
  final String exerciseId;
  final String exerciseName;
  final List<WorkoutSetLog> sets;

  Map<String, dynamic> toMap() => {
    'exerciseId': exerciseId,
    'exerciseName': exerciseName,
    'sets': sets.map((s) => s.toMap()).toList(),
  };
  factory WorkoutExerciseLog.fromMap(Map<String, dynamic> map) =>
      WorkoutExerciseLog(
        exerciseId: map['exerciseId'] as String,
        exerciseName: (map['exerciseName'] as String?) ?? '',
        sets: ((map['sets'] as List?) ?? const [])
            .whereType<Map>()
            .map((e) => WorkoutSetLog.fromMap(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.routineName,
    required this.startedAt,
    required this.finishedAt,
    required this.durationSeconds,
    required this.exercises,
    this.routineId,
  });

  final String id;
  final String? routineId;
  final String routineName;
  final DateTime startedAt;
  final DateTime finishedAt;
  final int durationSeconds;
  final List<WorkoutExerciseLog> exercises;

  int get totalSets =>
      exercises.fold(0, (a, e) => a + e.sets.where((s) => s.completed).length);
  int get totalReps => exercises.fold(
    0,
    (a, e) => a + e.sets.fold(0, (b, s) => b + (s.completed ? s.reps : 0)),
  );
  double get totalVolume => exercises.fold(
    0.0,
    (a, e) =>
        a +
        e.sets.fold(
          0.0,
          (b, s) => b + (s.completed ? (s.weightKg ?? 0) * s.reps : 0),
        ),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'routineId': routineId,
    'routineName': routineName,
    'startedAt': startedAt.toIso8601String(),
    'finishedAt': finishedAt.toIso8601String(),
    'durationSeconds': durationSeconds,
    'exercises': exercises.map((e) => e.toMap()).toList(),
  };

  factory WorkoutSession.fromMap(Map<String, dynamic> map) => WorkoutSession(
    id: map['id'] as String,
    routineId: map['routineId'] as String?,
    routineName: (map['routineName'] as String?) ?? 'Entrenamiento',
    startedAt: DateTime.parse(map['startedAt'] as String),
    finishedAt: DateTime.parse(map['finishedAt'] as String),
    durationSeconds: (map['durationSeconds'] as num?)?.toInt() ?? 0,
    exercises: ((map['exercises'] as List?) ?? const [])
        .whereType<Map>()
        .map((e) => WorkoutExerciseLog.fromMap(Map<String, dynamic>.from(e)))
        .toList(),
  );
}
