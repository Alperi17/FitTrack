import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/domain/repositories/progress_repository.dart';
import 'package:fittrack/features/progress/presentation/controllers/progress_controller.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('kilo ekleme progress ve dashboard verilerini yeniler', () async {
    final progressRepository = _FakeProgressRepository();
    final dashboardRepository = _FakeDashboardRepository();
    final container = ProviderContainer(
      overrides: [
        progressRepositoryProvider.overrideWithValue(progressRepository),
        dashboardRepositoryProvider.overrideWithValue(dashboardRepository),
      ],
    );
    addTearDown(container.dispose);
    final progressSubscription = container.listen(
      progressSummaryProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    final dashboardSubscription = container.listen(
      dashboardSummaryProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    addTearDown(progressSubscription.close);
    addTearDown(dashboardSubscription.close);
    await container.read(progressSummaryProvider.future);
    await container.read(dashboardSummaryProvider.future);
    await container.read(progressControllerProvider.future);

    final saved = await container
        .read(progressControllerProvider.notifier)
        .addWeight(
          AddWeightInput(valueKg: 81.2, measuredAt: DateTime(2026, 8, 11, 12)),
        );
    await container.pump();
    await container.read(progressSummaryProvider.future);
    await container.read(dashboardSummaryProvider.future);

    expect(saved, isTrue);
    expect(progressRepository.adds, 1);
    expect(progressRepository.loads, 2);
    expect(dashboardRepository.loads, 2);
  });

  test('tarih araligi secimi provider durumunu degistirir', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(progressRangeProvider), ProgressRange.sevenDays);
    container
        .read(progressRangeProvider.notifier)
        .select(ProgressRange.thirtyDays);
    expect(container.read(progressRangeProvider), ProgressRange.thirtyDays);
  });
}

const _emptySummary = ProgressSummary(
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

const _dashboard = DashboardSummary(
  displayName: 'QA',
  calorieTarget: 0,
  consumedCalories: 0,
  proteinTarget: 0,
  consumedProtein: 0,
  carbohydrateTarget: 0,
  consumedCarbohydrate: 0,
  fatTarget: 0,
  consumedFat: 0,
  waterTargetMl: 0,
  consumedWaterMl: 0,
  todayWorkoutTitle: null,
  todayWorkoutExerciseCount: 0,
  currentWeightKg: null,
  targetWeightKg: null,
  completedWorkoutsThisWeek: 0,
);

class _FakeProgressRepository implements ProgressRepository {
  var loads = 0;
  var adds = 0;

  @override
  Future<Result<void>> addWeight(AddWeightInput input) async {
    adds++;
    return const Success(null);
  }

  @override
  Future<Result<ProgressSummary>> loadProgress(ProgressRange range) async {
    loads++;
    return const Success(_emptySummary);
  }
}

class _FakeDashboardRepository implements DashboardRepository {
  var loads = 0;

  @override
  Future<Result<void>> addWater(int amountMl) async => const Success(null);

  @override
  Future<Result<DashboardSummary>> loadDashboard() async {
    loads++;
    return const Success(_dashboard);
  }
}
