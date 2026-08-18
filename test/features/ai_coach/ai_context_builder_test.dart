import 'dart:convert';

import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/ai_coach/data/repositories/local_ai_coach_repository.dart';
import 'package:fittrack/features/ai_coach/data/services/ai_context_builder.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:fittrack/features/nutrition/domain/repositories/nutrition_repository.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:fittrack/features/programs/domain/repositories/program_repository.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/domain/repositories/progress_repository.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/domain/repositories/workout_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AiContextBuilder', () {
    test('nutrition hedef, tüketim ve kalan değerlerini oluşturur', () async {
      final context = await _builder().build(const AiCoachContextRequest());

      expect(context.nutrition?.hasLoggedFood, isTrue);
      expect(context.nutrition?.calories.consumed, 650);
      expect(context.nutrition?.calories.remaining, 1550);
      expect(context.nutrition?.protein.remaining, 105);
      expect(context.nutrition?.carbohydrate.remaining, 180);
      expect(context.nutrition?.fat.remaining, 50);
    });

    test('yarının workout ve dinlenme günü durumunu oluşturur', () async {
      final context = await _builder().build(const AiCoachContextRequest());

      expect(context.program?.todayIsRestDay, isTrue);
      expect(context.program?.tomorrowIsRestDay, isFalse);
      expect(context.program?.tomorrow?.title, 'Çekiş');
      expect(context.program?.tomorrow?.exercises.single.name, 'Lat Pulldown');
      expect(context.program?.tomorrow?.exercises.single.targetSets, 3);
      expect(context.program?.tomorrow?.exercises.single.targetRepsMin, 8);
      expect(context.program?.tomorrow?.exercises.single.targetRepsMax, 10);
    });

    test('workout geçmişi, performans, hacim trendi ve PR üretir', () async {
      final context = await _builder().build(
        const AiCoachContextRequest.forExercise('lat pulldown'),
      );
      final performance = context.exercisePerformances.single;

      expect(context.workout?.recentCompletedWorkouts, hasLength(2));
      expect(context.workout?.lastCompletedWorkout?.durationSeconds, 3600);
      expect(performance.lastPerformance?.sets.first.weightKg, 55);
      expect(performance.lastPerformance?.sets.first.reps, 10);
      expect(performance.previousPerformance?.sets.first.weightKg, 50);
      expect(performance.bestWeightKg, 57.5);
      expect(performance.bestReps, 12);
      expect(performance.bestSessionVolumeKg, 1545);
      expect(performance.recentVolumeChangePercent, 3);
      expect(performance.exerciseId, 'lat');
      expect(performance.programTarget?.targetSets, 3);
      expect(performance.signals.weightIncreased, isTrue);
      expect(performance.signals.volumeIncreased, isTrue);
      expect(performance.recommendation.canRecommend, isTrue);
      expect(performance.recommendation.suggestedWeightKg, 55);
      expect(
        performance.personalRecords.map((record) => record.type),
        containsAll(['max_weight', 'max_reps', 'max_volume']),
      );
    });

    test('kilo ve 7/30 günlük progress özetini oluşturur', () async {
      final context = await _builder().build(const AiCoachContextRequest());

      expect(context.progress?.currentWeightKg, 82);
      expect(context.progress?.previousWeightKg, 83);
      expect(context.progress?.weightChangeKg, -1);
      expect(context.progress?.completedWorkoutsLast7Days, 1);
      expect(context.progress?.completedWorkoutsLast30Days, 2);
      expect(context.progress?.personalRecordCount, 3);
      expect(context.progress?.weightTrend, hasLength(3));
      expect(context.user?.fitnessGoal, 'muscle_gain');
      expect(context.user?.trainingLevel, 'intermediate');
    });

    test('context JSON hassas kimlik bilgileri içermez', () async {
      final encoded = jsonEncode(
        (await _builder().build(const AiCoachContextRequest())).toJson(),
      ).toLowerCase();

      for (final forbidden in [
        'password',
        'access_token',
        'refresh_token',
        'service_role',
        'secret',
        'email',
        'user_id',
      ]) {
        expect(encoded, isNot(contains(forbidden)));
      }
    });

    test(
      'repositorylere yalnız birer kez gider ve progress aralığı 30 gündür',
      () async {
        final nutrition = _NutritionRepository(_nutritionDay);
        final program = _ProgramRepository(_program);
        final progress = _ProgressRepository(_progress);
        final workout = _WorkoutRepository(null);
        final builder = AiContextBuilder(
          nutrition,
          program,
          progress,
          workout,
          now: _now,
        );

        await builder.build(const AiCoachContextRequest());

        expect(nutrition.loads, 1);
        expect(program.loads, 1);
        expect(progress.loads, 1);
        expect(progress.lastRange, ProgressRange.thirtyDays);
        expect(workout.loads, 1);
      },
    );

    test(
      'food candidates gerçek katalogdan ve hedefe göre oluşturulur',
      () async {
        final context = await _builder().build(
          const AiCoachContextRequest(
            scopes: {AiContextScope.nutrition, AiContextScope.foodCandidates},
            nutritionRecommendationKind:
                AiNutritionRecommendationKind.singleFood,
            requestedNutritionTarget: AiRequestedNutritionTarget(proteinG: 30),
          ),
        );

        final recommendations = context.nutritionRecommendations!;
        expect(recommendations.candidates, isNotEmpty);
        expect(recommendations.candidates.first.foodId, 'chicken');
        expect(recommendations.candidates.first.name, 'Tavuk Göğsü');
      },
    );

    test(
      'recommendation intent katalog yükler ve önerileri context içine koyar',
      () async {
        final nutrition = _NutritionRepository(_nutritionDay);
        final builder = AiContextBuilder(
          nutrition,
          _ProgramRepository(null),
          _ProgressRepository(_emptyProgress),
          _WorkoutRepository(null),
          now: _now,
        );
        final request = const AiCoachContextScopeResolver().resolve(
          'Bugün kalan kalorilerimle ne yemem gerekiyor sence?',
        );

        final context = await builder.build(request);

        expect(request.includes(AiContextScope.foodCandidates), isTrue);
        expect(nutrition.catalogLoads, 1);
        expect(context.nutritionRecommendations?.candidates, isNotEmpty);
        expect(
          context.nutritionRecommendations?.candidates.first.foodId,
          'chicken',
        );
        expect(context.toJson(), contains('nutrition_recommendations'));
      },
    );

    test('boş veri kaynaklarında sahte veri üretmez', () async {
      final context = await _builder(
        nutritionDay: _emptyNutritionDay,
        program: null,
        progress: _emptyProgress,
      ).build(const AiCoachContextRequest());

      expect(context.nutrition?.hasLoggedFood, isFalse);
      expect(context.nutrition?.calories.consumed, 0);
      expect(context.program, isNull);
      expect(context.workout?.recentCompletedWorkouts, isEmpty);
      expect(context.exercisePerformances, isEmpty);
      expect(context.progress?.currentWeightKg, isNull);
      expect(context.progress?.weightTrend, isEmpty);
    });

    test('nutrition var workout yok mixed state desteklenir', () async {
      final context = await _builder(
        progress: _emptyProgress,
      ).build(const AiCoachContextRequest());

      expect(context.nutrition?.hasLoggedFood, isTrue);
      expect(context.workout?.lastCompletedWorkout, isNull);
      expect(context.program, isNotNull);
    });

    test('workout var nutrition yok mixed state desteklenir', () async {
      final context = await _builder(
        nutritionDay: _emptyNutritionDay,
      ).build(const AiCoachContextRequest());

      expect(context.nutrition?.hasLoggedFood, isFalse);
      expect(context.workout?.lastCompletedWorkout, isNotNull);
      expect(context.exercisePerformances, isNotEmpty);
    });

    test('program var history yok mixed state desteklenir', () async {
      final context = await _builder(
        progress: _emptyProgress,
      ).build(const AiCoachContextRequest());

      expect(context.program?.tomorrow?.title, 'Çekiş');
      expect(context.workout?.recentCompletedWorkouts, isEmpty);
      expect(context.exercisePerformances, hasLength(1));
      expect(
        context.exercisePerformances.single.recommendation.reasonCode,
        'insufficient_history',
      );
    });

    test('programda ve geçmişte olmayan egzersize sayısal öneri üretmez', () async {
      final context = await _builder(
        program: null,
        progress: _emptyProgress,
      ).build(const AiCoachContextRequest.forExercise('lat pulldown'));

      final performance = context.exercisePerformances.single;
      expect(performance.recentSessions, isEmpty);
      expect(performance.recommendation.canRecommend, isFalse);
      expect(
        performance.recommendation.reasonCode,
        'exercise_not_in_active_program',
      );
      expect(performance.recommendation.suggestedWeightKg, isNull);
    });

    test(
      'egzersiz isteği yalnız ilgili performansı ve sınırlı geçmişi taşır',
      () async {
        final context = await _builder().build(
          const AiCoachContextRequest.forExercise('LAT PULLDOWN'),
        );

        expect(context.exercisePerformances, hasLength(1));
        expect(
          context.exercisePerformances.single.exerciseName,
          'Lat Pulldown',
        );
        expect(
          context.exercisePerformances.single.recentSessions,
          hasLength(2),
        );
        expect(context.nutrition, isNull);
      },
    );
  });
}

AiContextBuilder _builder({
  NutritionDay? nutritionDay,
  TrainingProgram? program = _program,
  ProgressSummary? progress,
  WorkoutSessionModel? activeWorkout,
}) {
  return AiContextBuilder(
    _NutritionRepository(nutritionDay ?? _nutritionDay),
    _ProgramRepository(program),
    _ProgressRepository(progress ?? _progress),
    _WorkoutRepository(activeWorkout),
    now: _now,
  );
}

DateTime _now() => DateTime(2026, 8, 13, 12);

const _targets = NutritionTargets(
  calories: 2200,
  proteinG: 160,
  carbohydrateG: 250,
  fatG: 70,
);

final _nutritionDay = NutritionDay(
  date: DateTime(2026, 8, 13),
  targets: _targets,
  meals: [
    NutritionMeal(
      type: const MealType(id: 'breakfast', name: 'Kahvaltı', sortOrder: 1),
      entries: [
        FoodEntry(
          id: 'food-entry',
          mealTypeId: 'breakfast',
          foodId: 'food',
          foodName: 'Yulaf',
          quantity: 100,
          unit: 'g',
          values: const NutritionValues(
            calories: 650,
            proteinG: 55,
            carbohydrateG: 70,
            fatG: 20,
          ),
          loggedAt: DateTime(2026, 8, 13, 9),
        ),
      ],
    ),
  ],
);

final _emptyNutritionDay = NutritionDay(
  date: DateTime(2026, 8, 13),
  targets: _targets,
  meals: const [],
);

const _program = TrainingProgram(
  id: 'program',
  title: 'Push Pull Legs',
  description: 'Program',
  goal: 'muscle_gain',
  level: 'intermediate',
  daysPerWeek: 3,
  splitType: 'push_pull_legs',
  equipment: ['Cable'],
  days: [
    ProgramDay(
      id: 'pull-day',
      dayNumber: 2,
      title: 'Çekiş',
      description: 'Sırt',
      scheduledWeekday: DateTime.friday,
      exercises: [
        ProgramExercise(
          id: 'planned-lat',
          exerciseId: 'lat',
          name: 'Lat Pulldown',
          primaryMuscleGroup: 'Sırt',
          equipment: 'Cable',
          exerciseType: 'strength',
          sortOrder: 1,
          targetSets: 3,
          targetRepsMin: 8,
          targetRepsMax: 10,
          restSeconds: 90,
        ),
      ],
    ),
  ],
);

final _latestWorkout = WorkoutHistoryItem(
  id: 'workout-latest',
  title: 'Çekiş',
  programName: 'Push Pull Legs',
  dayName: 'Gün 2',
  status: 'completed',
  startedAt: DateTime(2026, 8, 12, 10),
  endedAt: DateTime(2026, 8, 12, 11),
  exercises: const [
    WorkoutHistoryExercise(
      id: 'lat-latest',
      name: 'Lat Pulldown',
      exerciseType: 'strength',
      sortOrder: 1,
      sets: [
        WorkoutHistorySet(id: '1', setNumber: 1, weightKg: 55, reps: 10),
        WorkoutHistorySet(id: '2', setNumber: 2, weightKg: 55, reps: 9),
        WorkoutHistorySet(id: '3', setNumber: 3, weightKg: 50, reps: 10),
      ],
    ),
  ],
);

final _previousWorkout = WorkoutHistoryItem(
  id: 'workout-previous',
  title: 'Çekiş',
  programName: 'Push Pull Legs',
  dayName: 'Gün 2',
  status: 'completed',
  startedAt: DateTime(2026, 8, 6, 10),
  endedAt: DateTime(2026, 8, 6, 11),
  exercises: const [
    WorkoutHistoryExercise(
      id: 'lat-previous',
      name: 'Lat Pulldown',
      exerciseType: 'strength',
      sortOrder: 1,
      sets: [
        WorkoutHistorySet(id: '4', setNumber: 1, weightKg: 50, reps: 10),
        WorkoutHistorySet(id: '5', setNumber: 2, weightKg: 50, reps: 10),
        WorkoutHistorySet(id: '6', setNumber: 3, weightKg: 50, reps: 10),
      ],
    ),
  ],
);

final _progress = ProgressSummary(
  range: ProgressRange.thirtyDays,
  currentWeightKg: 82,
  targetWeightKg: 78,
  weightChangeKg: -2,
  remainingWeightKg: 4,
  completedWorkoutsThisWeek: 2,
  totalCompletedWorkouts: 12,
  personalRecordCount: 3,
  dailyCalorieTarget: 2200,
  proteinTargetG: 160,
  carbohydrateTargetG: 250,
  fatTargetG: 70,
  averageCalories: 2050,
  nutritionLoggedDayCount: 7,
  weightHistory: [
    WeightMeasurement(id: 'w1', valueKg: 84, measuredAt: DateTime(2026, 7, 20)),
    WeightMeasurement(id: 'w2', valueKg: 83, measuredAt: DateTime(2026, 8, 6)),
    WeightMeasurement(id: 'w3', valueKg: 82, measuredAt: DateTime(2026, 8, 13)),
  ],
  workoutHistory: [_latestWorkout, _previousWorkout],
  personalRecords: [
    PersonalRecordItem(
      id: 'pr-weight',
      exerciseName: 'Lat Pulldown',
      recordType: 'max_weight',
      value: 57.5,
      unit: 'kg',
      achievedAt: DateTime(2026, 8, 12),
    ),
    PersonalRecordItem(
      id: 'pr-reps',
      exerciseName: 'Lat Pulldown',
      recordType: 'max_reps',
      value: 12,
      unit: 'reps',
      achievedAt: DateTime(2026, 8, 12),
    ),
    PersonalRecordItem(
      id: 'pr-volume',
      exerciseName: 'Lat Pulldown',
      recordType: 'max_volume',
      value: 1622.5,
      unit: 'kg_reps',
      achievedAt: DateTime(2026, 8, 12),
    ),
  ],
  nutritionHistory: const [],
  mainGoal: 'muscle_gain',
  trainingLevel: 'intermediate',
);

const _emptyProgress = ProgressSummary(
  range: ProgressRange.thirtyDays,
  currentWeightKg: null,
  targetWeightKg: null,
  weightChangeKg: null,
  remainingWeightKg: null,
  completedWorkoutsThisWeek: 0,
  totalCompletedWorkouts: 0,
  personalRecordCount: 0,
  dailyCalorieTarget: null,
  proteinTargetG: null,
  carbohydrateTargetG: null,
  fatTargetG: null,
  averageCalories: null,
  nutritionLoggedDayCount: 0,
  weightHistory: [],
  workoutHistory: [],
  personalRecords: [],
  nutritionHistory: [],
);

class _NutritionRepository implements NutritionRepository {
  _NutritionRepository(this.day);

  final NutritionDay day;
  int loads = 0;
  int catalogLoads = 0;

  @override
  Future<Result<NutritionDay>> loadDay(DateTime date) async {
    loads++;
    return Success(day);
  }

  @override
  Future<Result<void>> addFoodEntry(AddFoodEntryInput input) =>
      throw UnimplementedError();
  @override
  Future<Result<FoodItem>> createCustomFood(CustomFoodInput input) =>
      throw UnimplementedError();
  @override
  Future<Result<void>> deleteFoodEntry(String entryId) =>
      throw UnimplementedError();
  @override
  Future<Result<FoodCatalog>> loadCatalog() async {
    catalogLoads++;
    return const Success(
      FoodCatalog(
        foods: [
          FoodItem(
            id: 'chicken',
            name: 'Tavuk Göğsü',
            source: 'public',
            servingQuantity: 100,
            servingUnit: 'g',
            calories: 165,
            proteinG: 31,
            carbohydrateG: 0,
            fatG: 3.6,
            isFavorite: false,
          ),
        ],
      ),
    );
  }

  @override
  Future<Result<void>> repeatFoodEntry(RepeatFoodEntryInput input) =>
      throw UnimplementedError();
  @override
  Future<Result<void>> setFavorite(String foodId, bool isFavorite) =>
      throw UnimplementedError();
  @override
  Future<Result<void>> updateFoodEntry(UpdateFoodEntryInput input) =>
      throw UnimplementedError();
}

class _ProgramRepository implements ProgramRepository {
  _ProgramRepository(this.program);

  final TrainingProgram? program;
  int loads = 0;

  @override
  Future<Result<void>> addExercise(String dayId, ProgramExerciseInput input) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> updateExercise(String id, ProgramExerciseInput input) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> deleteExercise(String id) => throw UnimplementedError();

  @override
  Future<Result<TrainingProgram?>> loadActiveProgram() async {
    loads++;
    return Success(program);
  }

  @override
  Future<Result<String>> joinProgram(String templateId) =>
      throw UnimplementedError();
  @override
  Future<Result<List<TrainingProgram>>> loadCatalog() =>
      throw UnimplementedError();
  @override
  Future<Result<TrainingProgram>> loadTemplate(String templateId) =>
      throw UnimplementedError();
}

class _ProgressRepository implements ProgressRepository {
  _ProgressRepository(this.summary);

  final ProgressSummary summary;
  int loads = 0;
  ProgressRange? lastRange;

  @override
  Future<Result<ProgressSummary>> loadProgress(ProgressRange range) async {
    loads++;
    lastRange = range;
    return Success(summary);
  }

  @override
  Future<Result<void>> addWeight(AddWeightInput input) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> addBodyMeasurement(AddBodyMeasurementInput input) =>
      throw UnimplementedError();

  @override
  Future<Result<BodyMeasurementSeries>> loadBodyMeasurements(
    BodyMeasurementType type,
    ProgressRange range,
  ) => throw UnimplementedError();
}

class _WorkoutRepository implements WorkoutRepository {
  _WorkoutRepository(this.activeWorkout);

  final WorkoutSessionModel? activeWorkout;
  int loads = 0;

  @override
  Future<Result<WorkoutSessionModel?>> loadActiveWorkout() async {
    loads++;
    return Success(activeWorkout);
  }

  @override
  Future<Result<void>> cancelWorkout(String sessionId) =>
      throw UnimplementedError();
  @override
  Future<Result<WorkoutSummary>> completeWorkout(String sessionId) =>
      throw UnimplementedError();
  @override
  Future<Result<WorkoutSessionModel>> loadWorkout(String sessionId) =>
      throw UnimplementedError();
  @override
  Future<Result<String>> startWorkout(String programDayId) =>
      throw UnimplementedError();
  @override
  Future<Result<void>> completeSet(String setId, WorkoutSetInput input) =>
      throw UnimplementedError();
}
