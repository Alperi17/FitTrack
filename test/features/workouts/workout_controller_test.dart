import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fittrack/features/workouts/presentation/controllers/workout_controller.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('workout tamamlama dashboard ve progress verilerini yeniler', () async {
    var dashboardLoads = 0;
    var progressLoads = 0;
    var gamificationLoads = 0;
    final container = ProviderContainer(
      overrides: [
        workoutRepositoryProvider.overrideWithValue(_Repository()),
        dashboardSummaryProvider.overrideWith((ref) async {
          dashboardLoads++;
          return _dashboard;
        }),
        progressSummaryProvider.overrideWith((ref) async {
          progressLoads++;
          return _progress;
        }),
        gamificationSummaryProvider.overrideWith((ref) async {
          gamificationLoads++;
          return _gamification;
        }),
      ],
    );
    addTearDown(container.dispose);
    final dashboardSubscription = container.listen(
      dashboardSummaryProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    final progressSubscription = container.listen(
      progressSummaryProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    final gamificationSubscription = container.listen(
      gamificationSummaryProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    addTearDown(dashboardSubscription.close);
    addTearDown(progressSubscription.close);
    addTearDown(gamificationSubscription.close);
    await container.read(dashboardSummaryProvider.future);
    await container.read(progressSummaryProvider.future);
    await container.read(gamificationSummaryProvider.future);
    await container.read(workoutControllerProvider.future);

    final result = await container
        .read(workoutControllerProvider.notifier)
        .completeWorkout('session-id');
    await container.read(dashboardSummaryProvider.future);
    await container.read(progressSummaryProvider.future);
    await container.read(gamificationSummaryProvider.future);

    expect(result?.sessionId, 'session-id');
    expect(dashboardLoads, 2);
    expect(progressLoads, 2);
    expect(gamificationLoads, 2);
  });

  test(
    'basarisiz workout completion gamification verisini yenilemez',
    () async {
      var loads = 0;
      final container = ProviderContainer(
        overrides: [
          workoutRepositoryProvider.overrideWithValue(
            _Repository(
              result: const Failure(DatabaseException('Tamamlanamadı.')),
            ),
          ),
          gamificationSummaryProvider.overrideWith((ref) async {
            loads++;
            return _gamification;
          }),
        ],
      );
      addTearDown(container.dispose);
      final subscription = container.listen(
        gamificationSummaryProvider,
        (previous, next) {},
        fireImmediately: true,
      );
      addTearDown(subscription.close);
      await container.read(gamificationSummaryProvider.future);
      await container.read(workoutControllerProvider.future);

      final result = await container
          .read(workoutControllerProvider.notifier)
          .completeWorkout('session-id');
      await container.pump();

      expect(result, isNull);
      expect(loads, 1);
    },
  );
}

const _dashboard = DashboardSummary(
  displayName: 'QA',
  calorieTarget: 2200,
  consumedCalories: 0,
  proteinTarget: 150,
  consumedProtein: 0,
  carbohydrateTarget: 230,
  consumedCarbohydrate: 0,
  fatTarget: 70,
  consumedFat: 0,
  waterTargetMl: 2500,
  consumedWaterMl: 0,
  todayWorkoutProgramDayId: null,
  todayWorkoutTitle: null,
  todayWorkoutExerciseCount: 0,
  currentWeightKg: null,
  targetWeightKg: null,
  completedWorkoutsThisWeek: 0,
);

const _progress = ProgressSummary(
  range: ProgressRange.sevenDays,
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

const _gamification = GamificationSummary(
  totalXp: 0,
  level: 1,
  currentLevelXp: 0,
  nextLevelXp: 500,
  weeklyStreak: 0,
  achievements: [],
);

class _Repository implements WorkoutRepository {
  const _Repository({this.result});

  final Result<WorkoutSummary>? result;

  @override
  Future<Result<WorkoutSummary>> completeWorkout(String sessionId) async =>
      result ??
      Success(
        WorkoutSummary(
          sessionId: sessionId,
          durationSeconds: 600,
          totalSets: 3,
          totalVolumeKg: 300,
          newPrCount: 0,
        ),
      );

  @override
  Future<Result<void>> cancelWorkout(String sessionId) =>
      throw UnimplementedError();
  @override
  Future<Result<void>> completeSet(String setId, WorkoutSetInput input) =>
      throw UnimplementedError();
  @override
  Future<Result<WorkoutSessionModel?>> loadActiveWorkout() =>
      throw UnimplementedError();
  @override
  Future<Result<WorkoutSessionModel>> loadWorkout(String sessionId) =>
      throw UnimplementedError();
  @override
  Future<Result<String>> startWorkout(String programDayId) =>
      throw UnimplementedError();
}
