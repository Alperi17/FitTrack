enum AiContextScope {
  user,
  nutrition,
  program,
  workout,
  exercisePerformance,
  progress,
}

class AiCoachContextRequest {
  const AiCoachContextRequest({
    this.scopes = const {
      AiContextScope.user,
      AiContextScope.nutrition,
      AiContextScope.program,
      AiContextScope.workout,
      AiContextScope.exercisePerformance,
      AiContextScope.progress,
    },
    this.exerciseQuery,
    this.maxRecentWorkouts = 10,
    this.maxExerciseSessions = 3,
    this.maxExercises = 12,
  });

  const AiCoachContextRequest.forExercise(String exercise)
    : scopes = const {
        AiContextScope.user,
        AiContextScope.program,
        AiContextScope.workout,
        AiContextScope.exercisePerformance,
        AiContextScope.progress,
      },
      exerciseQuery = exercise,
      maxRecentWorkouts = 10,
      maxExerciseSessions = 3,
      maxExercises = 1;

  final Set<AiContextScope> scopes;
  final String? exerciseQuery;
  final int maxRecentWorkouts;
  final int maxExerciseSessions;
  final int maxExercises;

  bool includes(AiContextScope scope) => scopes.contains(scope);

  @override
  bool operator ==(Object other) {
    return other is AiCoachContextRequest &&
        other.scopes.length == scopes.length &&
        other.scopes.containsAll(scopes) &&
        other.exerciseQuery == exerciseQuery &&
        other.maxRecentWorkouts == maxRecentWorkouts &&
        other.maxExerciseSessions == maxExerciseSessions &&
        other.maxExercises == maxExercises;
  }

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(scopes),
    exerciseQuery,
    maxRecentWorkouts,
    maxExerciseSessions,
    maxExercises,
  );
}

class AiCoachContext {
  const AiCoachContext({
    required this.generatedAt,
    this.user,
    this.nutrition,
    this.program,
    this.workout,
    this.exercisePerformances = const [],
    this.progress,
  });

  final DateTime generatedAt;
  final AiUserFitnessContext? user;
  final AiNutritionContext? nutrition;
  final AiProgramContext? program;
  final AiWorkoutContext? workout;
  final List<AiExercisePerformanceContext> exercisePerformances;
  final AiProgressContext? progress;

  Map<String, Object?> toJson() => {
    'generated_at': generatedAt.toUtc().toIso8601String(),
    if (user != null) 'user_fitness': user!.toJson(),
    if (nutrition != null) 'nutrition': nutrition!.toJson(),
    if (program != null) 'program': program!.toJson(),
    if (workout != null) 'workout': workout!.toJson(),
    if (exercisePerformances.isNotEmpty)
      'exercise_performance': exercisePerformances
          .map((item) => item.toJson())
          .toList(growable: false),
    if (progress != null) 'progress': progress!.toJson(),
  };
}

class AiUserFitnessContext {
  const AiUserFitnessContext({
    this.currentWeightKg,
    this.targetWeightKg,
    this.fitnessGoal,
    this.trainingLevel,
    this.activeProgramName,
    this.programSplit,
    this.trainingDaysPerWeek,
  });

  final double? currentWeightKg;
  final double? targetWeightKg;
  final String? fitnessGoal;
  final String? trainingLevel;
  final String? activeProgramName;
  final String? programSplit;
  final int? trainingDaysPerWeek;

  Map<String, Object?> toJson() => {
    'current_weight_kg': currentWeightKg,
    'target_weight_kg': targetWeightKg,
    'fitness_goal': fitnessGoal,
    'training_level': trainingLevel,
    'active_program': activeProgramName,
    'program_split': programSplit,
    'training_days_per_week': trainingDaysPerWeek,
  };
}

class AiNutritionContext {
  const AiNutritionContext({
    required this.date,
    required this.calories,
    required this.protein,
    required this.carbohydrate,
    required this.fat,
    required this.hasLoggedFood,
  });

  final DateTime date;
  final AiNutrientBalance calories;
  final AiNutrientBalance protein;
  final AiNutrientBalance carbohydrate;
  final AiNutrientBalance fat;
  final bool hasLoggedFood;

  Map<String, Object?> toJson() => {
    'date': _date(date),
    'has_logged_food': hasLoggedFood,
    'calories': calories.toJson(),
    'protein_g': protein.toJson(),
    'carbohydrate_g': carbohydrate.toJson(),
    'fat_g': fat.toJson(),
  };
}

class AiNutrientBalance {
  const AiNutrientBalance({
    required this.target,
    required this.consumed,
    required this.remaining,
  });

  final double target;
  final double consumed;
  final double remaining;

  Map<String, Object?> toJson() => {
    'target': target,
    'consumed': consumed,
    'remaining': remaining,
  };
}

class AiProgramContext {
  const AiProgramContext({
    required this.name,
    required this.splitType,
    required this.daysPerWeek,
    required this.weeklySchedule,
    required this.today,
    required this.tomorrow,
  });

  final String name;
  final String splitType;
  final int daysPerWeek;
  final List<AiPlannedWorkoutContext> weeklySchedule;
  final AiPlannedWorkoutContext? today;
  final AiPlannedWorkoutContext? tomorrow;

  bool get todayIsRestDay => today == null;
  bool get tomorrowIsRestDay => tomorrow == null;

  Map<String, Object?> toJson() => {
    'name': name,
    'split_type': splitType,
    'days_per_week': daysPerWeek,
    'today_is_rest_day': todayIsRestDay,
    'tomorrow_is_rest_day': tomorrowIsRestDay,
    'today': today?.toJson(),
    'tomorrow': tomorrow?.toJson(),
    'weekly_schedule': weeklySchedule
        .map((day) => day.toJson())
        .toList(growable: false),
  };
}

class AiPlannedWorkoutContext {
  const AiPlannedWorkoutContext({
    required this.weekday,
    required this.dayNumber,
    required this.title,
    required this.exercises,
  });

  final int weekday;
  final int dayNumber;
  final String title;
  final List<AiPlannedExerciseContext> exercises;

  Map<String, Object?> toJson() => {
    'weekday': weekday,
    'day_number': dayNumber,
    'title': title,
    'exercises': exercises
        .map((exercise) => exercise.toJson())
        .toList(growable: false),
  };
}

class AiPlannedExerciseContext {
  const AiPlannedExerciseContext({
    required this.name,
    required this.order,
    this.targetSets,
    this.targetRepsMin,
    this.targetRepsMax,
    this.targetDurationSeconds,
    this.targetDistanceKm,
    this.restSeconds,
  });

  final String name;
  final int order;
  final int? targetSets;
  final int? targetRepsMin;
  final int? targetRepsMax;
  final int? targetDurationSeconds;
  final double? targetDistanceKm;
  final int? restSeconds;

  Map<String, Object?> toJson() => {
    'name': name,
    'order': order,
    'target_sets': targetSets,
    'target_reps_min': targetRepsMin,
    'target_reps_max': targetRepsMax,
    'target_duration_seconds': targetDurationSeconds,
    'target_distance_km': targetDistanceKm,
    'rest_seconds': restSeconds,
  };
}

class AiWorkoutContext {
  const AiWorkoutContext({
    required this.activeWorkout,
    required this.completedToday,
    required this.lastCompletedWorkout,
    required this.recentCompletedWorkouts,
  });

  final AiWorkoutSnapshot? activeWorkout;
  final AiWorkoutSnapshot? completedToday;
  final AiWorkoutSnapshot? lastCompletedWorkout;
  final List<AiWorkoutSnapshot> recentCompletedWorkouts;

  Map<String, Object?> toJson() => {
    'active': activeWorkout?.toJson(),
    'completed_today': completedToday?.toJson(),
    'last_completed': lastCompletedWorkout?.toJson(),
    'recent_completed': recentCompletedWorkouts
        .map((workout) => workout.toJson())
        .toList(growable: false),
  };
}

class AiWorkoutSnapshot {
  const AiWorkoutSnapshot({
    required this.title,
    required this.status,
    required this.startedAt,
    required this.durationSeconds,
    required this.totalSets,
    required this.totalVolumeKg,
    required this.exercises,
    this.programName,
    this.dayName,
  });

  final String title;
  final String? programName;
  final String? dayName;
  final String status;
  final DateTime startedAt;
  final int durationSeconds;
  final int totalSets;
  final double totalVolumeKg;
  final List<AiExerciseSessionContext> exercises;

  Map<String, Object?> toJson() => {
    'title': title,
    'program_name': programName,
    'day_name': dayName,
    'status': status,
    'started_at': startedAt.toUtc().toIso8601String(),
    'duration_seconds': durationSeconds,
    'total_sets': totalSets,
    'total_volume_kg': totalVolumeKg,
    'exercises': exercises
        .map((exercise) => exercise.toJson())
        .toList(growable: false),
  };
}

class AiExerciseSessionContext {
  const AiExerciseSessionContext({
    required this.name,
    required this.performedAt,
    required this.sets,
    required this.totalVolumeKg,
  });

  final String name;
  final DateTime performedAt;
  final List<AiCompletedSetContext> sets;
  final double totalVolumeKg;

  Map<String, Object?> toJson() => {
    'name': name,
    'performed_at': performedAt.toUtc().toIso8601String(),
    'total_volume_kg': totalVolumeKg,
    'sets': sets.map((set) => set.toJson()).toList(growable: false),
  };
}

class AiCompletedSetContext {
  const AiCompletedSetContext({
    required this.setNumber,
    this.weightKg,
    this.reps,
    this.durationSeconds,
    this.distanceKm,
  });

  final int setNumber;
  final double? weightKg;
  final int? reps;
  final int? durationSeconds;
  final double? distanceKm;

  double get volumeKg => (weightKg ?? 0) * (reps ?? 0);

  Map<String, Object?> toJson() => {
    'set_number': setNumber,
    'weight_kg': weightKg,
    'reps': reps,
    'duration_seconds': durationSeconds,
    'distance_km': distanceKm,
  };
}

class AiExercisePerformanceContext {
  const AiExercisePerformanceContext({
    required this.exerciseName,
    required this.recentSessions,
    required this.personalRecords,
    required this.bestWeightKg,
    required this.bestReps,
    required this.bestSessionVolumeKg,
    required this.recentVolumeChangePercent,
  });

  final String exerciseName;
  final List<AiExerciseSessionContext> recentSessions;
  final List<AiPersonalRecordContext> personalRecords;
  final double? bestWeightKg;
  final int? bestReps;
  final double? bestSessionVolumeKg;
  final double? recentVolumeChangePercent;

  AiExerciseSessionContext? get lastPerformance => recentSessions.firstOrNull;
  AiExerciseSessionContext? get previousPerformance =>
      recentSessions.length > 1 ? recentSessions[1] : null;

  Map<String, Object?> toJson() => {
    'exercise_name': exerciseName,
    'last_performance': lastPerformance?.toJson(),
    'previous_performance': previousPerformance?.toJson(),
    'best_weight_kg': bestWeightKg,
    'best_reps': bestReps,
    'best_session_volume_kg': bestSessionVolumeKg,
    'recent_volume_change_percent': recentVolumeChangePercent,
    'personal_records': personalRecords
        .map((record) => record.toJson())
        .toList(growable: false),
  };
}

class AiPersonalRecordContext {
  const AiPersonalRecordContext({
    required this.type,
    required this.value,
    required this.unit,
    required this.achievedAt,
  });

  final String type;
  final double value;
  final String unit;
  final DateTime achievedAt;

  Map<String, Object?> toJson() => {
    'type': type,
    'value': value,
    'unit': unit,
    'achieved_at': achievedAt.toUtc().toIso8601String(),
  };
}

class AiProgressContext {
  const AiProgressContext({
    required this.currentWeightKg,
    required this.previousWeightKg,
    required this.weightChangeKg,
    required this.targetWeightKg,
    required this.completedWorkoutsLast7Days,
    required this.completedWorkoutsLast30Days,
    required this.totalCompletedWorkouts,
    required this.personalRecordCount,
    required this.averageCalories,
    required this.weightTrend,
  });

  final double? currentWeightKg;
  final double? previousWeightKg;
  final double? weightChangeKg;
  final double? targetWeightKg;
  final int completedWorkoutsLast7Days;
  final int completedWorkoutsLast30Days;
  final int totalCompletedWorkouts;
  final int personalRecordCount;
  final double? averageCalories;
  final List<AiWeightPointContext> weightTrend;

  Map<String, Object?> toJson() => {
    'current_weight_kg': currentWeightKg,
    'previous_weight_kg': previousWeightKg,
    'weight_change_kg': weightChangeKg,
    'target_weight_kg': targetWeightKg,
    'completed_workouts_last_7_days': completedWorkoutsLast7Days,
    'completed_workouts_last_30_days': completedWorkoutsLast30Days,
    'total_completed_workouts': totalCompletedWorkouts,
    'personal_record_count': personalRecordCount,
    'average_calories': averageCalories,
    'weight_trend': weightTrend
        .map((point) => point.toJson())
        .toList(growable: false),
  };
}

class AiWeightPointContext {
  const AiWeightPointContext({required this.date, required this.valueKg});

  final DateTime date;
  final double valueKg;

  Map<String, Object?> toJson() => {'date': _date(date), 'value_kg': valueKg};
}

String _date(DateTime value) {
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '${value.year}-$month-$day';
}
