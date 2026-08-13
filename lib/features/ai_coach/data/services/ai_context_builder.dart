import 'dart:math' as math;

import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/ai_coach/data/services/ai_nutrition_recommendation_engine.dart';
import 'package:fittrack/features/ai_coach/data/services/ai_progressive_overload_analyzer.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:fittrack/features/nutrition/domain/repositories/nutrition_repository.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/domain/repositories/program_repository.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/domain/repositories/progress_repository.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/domain/repositories/workout_repository.dart';

class AiContextBuilder {
  AiContextBuilder(
    this._nutritionRepository,
    this._programRepository,
    this._progressRepository,
    this._workoutRepository, {
    DateTime Function()? now,
    this.overloadAnalyzer = const AiProgressiveOverloadAnalyzer(),
    this.nutritionEngine = const AiNutritionRecommendationEngine(),
  }) : _now = now ?? DateTime.now;

  final NutritionRepository _nutritionRepository;
  final ProgramRepository _programRepository;
  final ProgressRepository _progressRepository;
  final WorkoutRepository _workoutRepository;
  final DateTime Function() _now;
  final AiProgressiveOverloadAnalyzer overloadAnalyzer;
  final AiNutritionRecommendationEngine nutritionEngine;

  Future<AiCoachContext> build(AiCoachContextRequest request) async {
    final now = _now();
    final today = DateTime(now.year, now.month, now.day);
    final needsProgram =
        request.includes(AiContextScope.user) ||
        request.includes(AiContextScope.program);
    final needsProgress =
        request.includes(AiContextScope.user) ||
        request.includes(AiContextScope.workout) ||
        request.includes(AiContextScope.exercisePerformance) ||
        request.includes(AiContextScope.progress);

    final values = await Future.wait<Object?>([
      request.includes(AiContextScope.nutrition)
          ? _require(_nutritionRepository.loadDay(today))
          : Future<NutritionDay?>.value(),
      needsProgram
          ? _require(_programRepository.loadActiveProgram())
          : Future<TrainingProgram?>.value(),
      needsProgress
          ? _require(_progressRepository.loadProgress(ProgressRange.thirtyDays))
          : Future<ProgressSummary?>.value(),
      request.includes(AiContextScope.workout)
          ? _require(_workoutRepository.loadActiveWorkout())
          : Future<WorkoutSessionModel?>.value(),
      request.includes(AiContextScope.foodCandidates)
          ? _require(_nutritionRepository.loadCatalog())
          : Future<FoodCatalog?>.value(),
    ]);

    final nutrition = values[0] as NutritionDay?;
    final program = values[1] as TrainingProgram?;
    final progress = values[2] as ProgressSummary?;
    final activeWorkout = values[3] as WorkoutSessionModel?;
    final foodCatalog = values[4] as FoodCatalog?;
    final recentWorkouts = _recentWorkouts(
      progress?.workoutHistory ?? const [],
      request.maxRecentWorkouts,
    );

    final nutritionContext = nutrition == null
        ? null
        : _nutritionContext(nutrition);
    return AiCoachContext(
      generatedAt: now,
      user: request.includes(AiContextScope.user)
          ? _userContext(progress, program)
          : null,
      nutrition: nutritionContext,
      program: request.includes(AiContextScope.program) && program != null
          ? _programContext(program, today)
          : null,
      workout: request.includes(AiContextScope.workout)
          ? _workoutContext(activeWorkout, recentWorkouts, today)
          : null,
      exercisePerformances:
          request.includes(AiContextScope.exercisePerformance) &&
              progress != null
          ? _exercisePerformance(
              progress,
              recentWorkouts,
              request,
              program,
              today,
            )
          : const [],
      progress: request.includes(AiContextScope.progress) && progress != null
          ? _progressContext(progress, today)
          : null,
      nutritionRecommendations:
          request.includes(AiContextScope.foodCandidates) &&
              nutritionContext != null &&
              foodCatalog != null
          ? nutritionEngine.build(
              kind: request.nutritionRecommendationKind,
              nutrition: nutritionContext,
              foods: foodCatalog.foods,
              requestedTarget: request.requestedNutritionTarget,
              availableFoodQueries: request.availableFoodQueries,
            )
          : null,
    );
  }

  Future<T> _require<T>(Future<Result<T>> future) async {
    return switch (await future) {
      Success<T>(:final data) => data,
      Failure<T>(:final error) => throw error,
    };
  }

  AiUserFitnessContext _userContext(
    ProgressSummary? progress,
    TrainingProgram? program,
  ) {
    return AiUserFitnessContext(
      currentWeightKg: progress?.currentWeightKg,
      targetWeightKg: progress?.targetWeightKg,
      fitnessGoal: progress?.mainGoal ?? program?.goal,
      trainingLevel: progress?.trainingLevel ?? program?.level,
      activeProgramName: program?.title,
      programSplit: program?.splitType,
      trainingDaysPerWeek: program?.daysPerWeek,
    );
  }

  AiNutritionContext _nutritionContext(NutritionDay day) {
    final totals = day.totals;
    return AiNutritionContext(
      date: day.date,
      hasLoggedFood: day.meals.any((meal) => meal.entries.isNotEmpty),
      calories: _balance(day.targets.calories.toDouble(), totals.calories),
      protein: _balance(day.targets.proteinG, totals.proteinG),
      carbohydrate: _balance(day.targets.carbohydrateG, totals.carbohydrateG),
      fat: _balance(day.targets.fatG, totals.fatG),
    );
  }

  AiNutrientBalance _balance(double target, double consumed) {
    return AiNutrientBalance(
      target: target,
      consumed: consumed,
      remaining: target - consumed,
    );
  }

  AiProgramContext _programContext(TrainingProgram program, DateTime today) {
    final schedule = program.days.map(_plannedWorkout).toList(growable: false);
    final tomorrowWeekday = today.add(const Duration(days: 1)).weekday;
    return AiProgramContext(
      name: program.title,
      splitType: program.splitType,
      daysPerWeek: program.daysPerWeek,
      weeklySchedule: schedule,
      today: schedule.where((day) => day.weekday == today.weekday).firstOrNull,
      tomorrow: schedule
          .where((day) => day.weekday == tomorrowWeekday)
          .firstOrNull,
    );
  }

  AiPlannedWorkoutContext _plannedWorkout(ProgramDay day) {
    return AiPlannedWorkoutContext(
      weekday: day.scheduledWeekday ?? 0,
      dayNumber: day.dayNumber,
      title: day.title,
      exercises: day.exercises
          .map(
            (exercise) => AiPlannedExerciseContext(
              name: exercise.name,
              exerciseId: exercise.exerciseId,
              order: exercise.sortOrder,
              targetSets: exercise.targetSets,
              targetRepsMin: exercise.targetRepsMin,
              targetRepsMax: exercise.targetRepsMax,
              targetDurationSeconds: exercise.targetDurationSeconds,
              targetDistanceKm: exercise.targetDistanceKm,
              restSeconds: exercise.restSeconds,
            ),
          )
          .toList(growable: false),
    );
  }

  List<WorkoutHistoryItem> _recentWorkouts(
    List<WorkoutHistoryItem> workouts,
    int limit,
  ) {
    final sorted = workouts.toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return sorted.take(math.max(limit, 0)).toList(growable: false);
  }

  AiWorkoutContext _workoutContext(
    WorkoutSessionModel? activeWorkout,
    List<WorkoutHistoryItem> recentWorkouts,
    DateTime today,
  ) {
    final snapshots = recentWorkouts
        .map(_completedWorkoutSnapshot)
        .toList(growable: false);
    return AiWorkoutContext(
      activeWorkout: activeWorkout == null
          ? null
          : _activeWorkoutSnapshot(activeWorkout),
      completedToday: snapshots
          .where((workout) => _sameDay(workout.startedAt, today))
          .firstOrNull,
      lastCompletedWorkout: snapshots.firstOrNull,
      recentCompletedWorkouts: snapshots,
    );
  }

  AiWorkoutSnapshot _completedWorkoutSnapshot(WorkoutHistoryItem workout) {
    return AiWorkoutSnapshot(
      title: workout.title,
      programName: workout.programName,
      dayName: workout.dayName,
      status: workout.status,
      startedAt: workout.startedAt,
      durationSeconds: workout.durationSeconds,
      totalSets: workout.totalSetCount,
      totalVolumeKg: workout.totalVolumeKg,
      exercises: workout.exercises
          .map(
            (exercise) => AiExerciseSessionContext(
              name: exercise.name,
              exerciseId: exercise.exerciseId,
              performedAt: workout.startedAt,
              sets: exercise.sets.map(_historySet).toList(growable: false),
              totalVolumeKg: exercise.totalVolumeKg,
            ),
          )
          .toList(growable: false),
    );
  }

  AiCompletedSetContext _historySet(WorkoutHistorySet set) {
    return AiCompletedSetContext(
      setNumber: set.setNumber,
      weightKg: set.weightKg,
      reps: set.reps,
      durationSeconds: set.durationSeconds,
      distanceKm: set.distanceKm,
    );
  }

  AiWorkoutSnapshot _activeWorkoutSnapshot(WorkoutSessionModel workout) {
    final exercises = workout.exercises
        .map((exercise) {
          final sets = exercise.sets
              .where((set) => set.isCompleted)
              .map(
                (set) => AiCompletedSetContext(
                  setNumber: set.setNumber,
                  weightKg: set.weightKg,
                  reps: set.reps,
                  durationSeconds: set.durationSeconds,
                  distanceKm: set.distanceKm,
                ),
              )
              .toList(growable: false);
          return AiExerciseSessionContext(
            name: exercise.name,
            exerciseId: exercise.exerciseId,
            performedAt: workout.startedAt,
            sets: sets,
            totalVolumeKg: sets.fold(0, (sum, set) => sum + set.volumeKg),
          );
        })
        .toList(growable: false);
    return AiWorkoutSnapshot(
      title: workout.title,
      programName: workout.programName,
      dayName: workout.dayName,
      status: workout.status,
      startedAt: workout.startedAt,
      durationSeconds: 0,
      totalSets: exercises.fold(0, (sum, item) => sum + item.sets.length),
      totalVolumeKg: exercises.fold(0, (sum, item) => sum + item.totalVolumeKg),
      exercises: exercises,
    );
  }

  List<AiExercisePerformanceContext> _exercisePerformance(
    ProgressSummary progress,
    List<WorkoutHistoryItem> workouts,
    AiCoachContextRequest request,
    TrainingProgram? program,
    DateTime today,
  ) {
    final groups = <String, _ExercisePerformanceAccumulator>{};
    final query = _normalize(request.exerciseQuery?.trim() ?? '');

    if (query.isNotEmpty) {
      for (final day in program?.days ?? const <ProgramDay>[]) {
        for (final exercise in day.exercises) {
          if (_normalize(exercise.name).contains(query)) {
            groups.putIfAbsent(
              _normalize(exercise.name),
              () => _ExercisePerformanceAccumulator(
                exercise.name,
                exercise.exerciseId,
              ),
            );
          }
        }
      }
      groups.putIfAbsent(
        query,
        () => _ExercisePerformanceAccumulator(
          request.exerciseQuery!.trim(),
          null,
        ),
      );
    } else {
      final tomorrowWeekday = today.add(const Duration(days: 1)).weekday;
      for (final day in program?.days ?? const <ProgramDay>[]) {
        if (day.scheduledWeekday != tomorrowWeekday) continue;
        for (final exercise in day.exercises) {
          groups.putIfAbsent(
            _normalize(exercise.name),
            () => _ExercisePerformanceAccumulator(
              exercise.name,
              exercise.exerciseId,
            ),
          );
        }
      }
    }

    for (final workout in workouts) {
      for (final exercise in workout.exercises) {
        final key = _normalize(exercise.name);
        if (query.isNotEmpty && !key.contains(query)) continue;
        final group = groups.putIfAbsent(
          key,
          () => _ExercisePerformanceAccumulator(
            exercise.name,
            exercise.exerciseId,
          ),
        );
        group.exerciseId ??= exercise.exerciseId;
        if (group.sessions.length < math.max(request.maxExerciseSessions, 0)) {
          group.sessions.add(
            AiExerciseSessionContext(
              name: exercise.name,
              performedAt: workout.startedAt,
              sets: exercise.sets.map(_historySet).toList(growable: false),
              totalVolumeKg: exercise.totalVolumeKg,
            ),
          );
        }
      }
    }

    for (final record in progress.personalRecords) {
      final key = _normalize(record.exerciseName);
      if (query.isNotEmpty && !key.contains(query)) continue;
      groups
          .putIfAbsent(
            key,
            () => _ExercisePerformanceAccumulator(record.exerciseName, null),
          )
          .records
          .add(
            AiPersonalRecordContext(
              type: record.recordType,
              value: record.value,
              unit: record.unit,
              achievedAt: record.achievedAt,
            ),
          );
    }

    return groups.values
        .take(math.max(request.maxExercises, 0))
        .map((group) {
          final target = _findProgramExercise(program, group.name);
          final analysis = overloadAnalyzer.analyze(
            sessions: group.sessions,
            personalRecords: group.records,
            programTarget: target,
          );
          return group.build(
            exerciseId: target?.exerciseId ?? group.exerciseId,
            programTarget: target,
            signals: analysis.signals,
            recommendation: analysis.recommendation,
          );
        })
        .toList(growable: false);
  }

  AiPlannedExerciseContext? _findProgramExercise(
    TrainingProgram? program,
    String exerciseName,
  ) {
    if (program == null) return null;
    final query = _normalize(exerciseName);
    for (final day in program.days) {
      for (final exercise in day.exercises) {
        if (_normalize(exercise.name) == query) {
          return AiPlannedExerciseContext(
            exerciseId: exercise.exerciseId,
            name: exercise.name,
            order: exercise.sortOrder,
            targetSets: exercise.targetSets,
            targetRepsMin: exercise.targetRepsMin,
            targetRepsMax: exercise.targetRepsMax,
            targetDurationSeconds: exercise.targetDurationSeconds,
            targetDistanceKm: exercise.targetDistanceKm,
            restSeconds: exercise.restSeconds,
          );
        }
      }
    }
    return null;
  }

  AiProgressContext _progressContext(ProgressSummary progress, DateTime today) {
    final visibleWeights = progress.weightHistory.toList()
      ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
    final currentWeight = progress.currentWeightKg;
    final previousWeight = visibleWeights.length > 1
        ? visibleWeights[visibleWeights.length - 2].valueKg
        : null;
    final sevenDayStart = today.subtract(const Duration(days: 6));
    final thirtyDayStart = today.subtract(const Duration(days: 29));
    final completedLast7Days = progress.workoutHistory
        .where((workout) => !workout.startedAt.isBefore(sevenDayStart))
        .length;
    final completedLast30Days = progress.workoutHistory
        .where((workout) => !workout.startedAt.isBefore(thirtyDayStart))
        .length;

    return AiProgressContext(
      currentWeightKg: currentWeight,
      previousWeightKg: previousWeight,
      weightChangeKg: currentWeight == null || previousWeight == null
          ? null
          : currentWeight - previousWeight,
      targetWeightKg: progress.targetWeightKg,
      completedWorkoutsLast7Days: completedLast7Days,
      completedWorkoutsLast30Days: completedLast30Days,
      totalCompletedWorkouts: progress.totalCompletedWorkouts,
      personalRecordCount: progress.personalRecordCount,
      averageCalories: progress.averageCalories,
      weightTrend: visibleWeights.reversed
          .take(10)
          .toList()
          .reversed
          .map(
            (weight) => AiWeightPointContext(
              date: weight.measuredAt,
              valueKg: weight.valueKg,
            ),
          )
          .toList(growable: false),
    );
  }

  bool _sameDay(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  String _normalize(String value) => value
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ı', 'i')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u');
}

class _ExercisePerformanceAccumulator {
  _ExercisePerformanceAccumulator(this.name, this.exerciseId);

  final String name;
  String? exerciseId;
  final List<AiExerciseSessionContext> sessions = [];
  final List<AiPersonalRecordContext> records = [];

  AiExercisePerformanceContext build({
    required String? exerciseId,
    required AiPlannedExerciseContext? programTarget,
    required AiProgressiveOverloadSignals signals,
    required AiProgressiveOverloadRecommendation recommendation,
  }) {
    final sets = sessions.expand((session) => session.sets);
    final sessionBestWeight = sets
        .map((set) => set.weightKg)
        .whereType<double>()
        .fold<double?>(null, _maxDouble);
    final sessionBestReps = sets
        .map((set) => set.reps)
        .whereType<int>()
        .fold<int?>(null, _maxInt);
    final sessionBestVolume = sessions
        .map((session) => session.totalVolumeKg)
        .fold<double?>(null, _maxDouble);
    final prWeight = _recordValue('max_weight');
    final prReps = _recordValue('max_reps')?.round();
    final latestVolume = sessions.firstOrNull?.totalVolumeKg;
    final previousVolume = sessions.length > 1
        ? sessions[1].totalVolumeKg
        : null;

    return AiExercisePerformanceContext(
      exerciseName: name,
      exerciseId: exerciseId,
      programTarget: programTarget,
      recentSessions: List.unmodifiable(sessions),
      personalRecords: List.unmodifiable(records),
      bestWeightKg: _maxDouble(sessionBestWeight, prWeight),
      bestReps: _maxInt(sessionBestReps, prReps),
      bestSessionVolumeKg: sessionBestVolume,
      recentVolumeChangePercent:
          latestVolume == null || previousVolume == null || previousVolume == 0
          ? null
          : ((latestVolume - previousVolume) / previousVolume) * 100,
      signals: signals,
      recommendation: recommendation,
    );
  }

  double? _recordValue(String type) {
    return records
        .where((record) => record.type == type)
        .map((record) => record.value)
        .fold<double?>(null, _maxDouble);
  }

  static double? _maxDouble(double? first, double? second) {
    if (first == null) return second;
    if (second == null) return first;
    return math.max(first, second);
  }

  static int? _maxInt(int? first, int? second) {
    if (first == null) return second;
    if (second == null) return first;
    return math.max(first, second);
  }
}
