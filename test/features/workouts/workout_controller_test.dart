import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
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
    addTearDown(dashboardSubscription.close);
    addTearDown(progressSubscription.close);
    await container.read(dashboardSummaryProvider.future);
    await container.read(progressSummaryProvider.future);
    await container.read(workoutControllerProvider.future);

    final result = await container
        .read(workoutControllerProvider.notifier)
        .completeWorkout('session-id');
    await container.read(dashboardSummaryProvider.future);
    await container.read(progressSummaryProvider.future);

    expect(result?.sessionId, 'session-id');
    expect(dashboardLoads, 2);
    expect(progressLoads, 2);
  });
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

class _Repository implements WorkoutRepository {
  @override
  Future<Result<WorkoutSummary>> completeWorkout(String sessionId) async =>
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
