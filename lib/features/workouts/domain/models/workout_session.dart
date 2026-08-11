class WorkoutSessionModel {
  const WorkoutSessionModel({
    required this.id,
    required this.title,
    required this.programName,
    required this.dayName,
    required this.status,
    required this.startedAt,
    required this.exercises,
    this.endedAt,
  });

  final String id;
  final String title;
  final String programName;
  final String dayName;
  final String status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final List<WorkoutExercise> exercises;

  int get completedSetCount => exercises.fold(
    0,
    (total, exercise) =>
        total + exercise.sets.where((set) => set.isCompleted).length,
  );

  int get totalSetCount =>
      exercises.fold(0, (total, exercise) => total + exercise.sets.length);

  int get firstIncompleteExerciseIndex {
    final index = exercises.indexWhere(
      (exercise) => exercise.sets.any((set) => !set.isCompleted),
    );
    return index < 0 ? exercises.length - 1 : index;
  }
}

class WorkoutExercise {
  const WorkoutExercise({
    required this.id,
    required this.exerciseId,
    required this.name,
    required this.exerciseType,
    required this.sortOrder,
    required this.restSeconds,
    required this.sets,
  });

  final String id;
  final String exerciseId;
  final String name;
  final String exerciseType;
  final int sortOrder;
  final int restSeconds;
  final List<WorkoutSetEntry> sets;
}

class WorkoutSetEntry {
  const WorkoutSetEntry({
    required this.id,
    required this.setNumber,
    required this.isCompleted,
    this.weightKg,
    this.reps,
    this.durationSeconds,
    this.distanceKm,
    this.completedAt,
  });

  final String id;
  final int setNumber;
  final bool isCompleted;
  final double? weightKg;
  final int? reps;
  final int? durationSeconds;
  final double? distanceKm;
  final DateTime? completedAt;
}

class WorkoutSetInput {
  const WorkoutSetInput({
    this.weightKg,
    this.reps,
    this.durationSeconds,
    this.distanceKm,
  });

  final double? weightKg;
  final int? reps;
  final int? durationSeconds;
  final double? distanceKm;
}

class WorkoutSummary {
  const WorkoutSummary({
    required this.sessionId,
    required this.durationSeconds,
    required this.totalSets,
    required this.totalVolumeKg,
    required this.newPrCount,
  });

  final String sessionId;
  final int durationSeconds;
  final int totalSets;
  final double totalVolumeKg;
  final int newPrCount;
}
