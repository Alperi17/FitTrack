import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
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
    var gamificationLoads = 0;
    final container = ProviderContainer(
      overrides: [
        progressRepositoryProvider.overrideWithValue(progressRepository),
        dashboardRepositoryProvider.overrideWithValue(dashboardRepository),
        gamificationSummaryProvider.overrideWith((ref) async {
          gamificationLoads++;
          return _gamification;
        }),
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
    final gamificationSubscription = container.listen(
      gamificationSummaryProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    addTearDown(progressSubscription.close);
    addTearDown(dashboardSubscription.close);
    addTearDown(gamificationSubscription.close);
    await container.read(progressSummaryProvider.future);
    await container.read(dashboardSummaryProvider.future);
    await container.read(gamificationSummaryProvider.future);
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
    expect(gamificationLoads, 1);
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

  test('vucut olcumu ilgili seri ve gamification verisini yeniler', () async {
    final progressRepository = _FakeProgressRepository();
    final dashboardRepository = _FakeDashboardRepository();
    var gamificationLoads = 0;
    final container = ProviderContainer(
      overrides: [
        progressRepositoryProvider.overrideWithValue(progressRepository),
        dashboardRepositoryProvider.overrideWithValue(dashboardRepository),
        gamificationSummaryProvider.overrideWith((ref) async {
          gamificationLoads++;
          return _gamification;
        }),
      ],
    );
    addTearDown(container.dispose);
    final query = (
      type: BodyMeasurementType.chest,
      range: ProgressRange.sevenDays,
    );
    final bodySubscription = container.listen(
      bodyMeasurementsProvider(query),
      (previous, next) {},
      fireImmediately: true,
    );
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
    final gamificationSubscription = container.listen(
      gamificationSummaryProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    addTearDown(bodySubscription.close);
    addTearDown(progressSubscription.close);
    addTearDown(dashboardSubscription.close);
    addTearDown(gamificationSubscription.close);
    await container.read(bodyMeasurementsProvider(query).future);
    await container.read(progressSummaryProvider.future);
    await container.read(dashboardSummaryProvider.future);
    await container.read(gamificationSummaryProvider.future);
    await container.read(progressControllerProvider.future);

    final saved = await container
        .read(progressControllerProvider.notifier)
        .addBodyMeasurement(
          AddBodyMeasurementInput(
            type: BodyMeasurementType.chest,
            valueCm: 101.5,
            measuredAt: DateTime(2026, 8, 11, 12),
          ),
        );
    await container.pump();
    await container.read(bodyMeasurementsProvider(query).future);
    await container.read(gamificationSummaryProvider.future);

    expect(saved, isTrue);
    expect(progressRepository.bodyAdds, 1);
    expect(progressRepository.bodyLoads, 2);
    expect(progressRepository.loads, 1);
    expect(dashboardRepository.loads, 1);
    expect(gamificationLoads, 2);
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

const _gamification = GamificationSummary(
  totalXp: 0,
  level: 1,
  currentLevelXp: 0,
  nextLevelXp: 500,
  weeklyStreak: 0,
  achievements: [],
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
  todayWorkoutProgramDayId: null,
  todayWorkoutTitle: null,
  todayWorkoutExerciseCount: 0,
  currentWeightKg: null,
  targetWeightKg: null,
  completedWorkoutsThisWeek: 0,
);

class _FakeProgressRepository implements ProgressRepository {
  var loads = 0;
  var adds = 0;
  var bodyLoads = 0;
  var bodyAdds = 0;

  @override
  Future<Result<void>> addBodyMeasurement(AddBodyMeasurementInput input) async {
    bodyAdds++;
    return const Success(null);
  }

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

  @override
  Future<Result<BodyMeasurementSeries>> loadBodyMeasurements(
    BodyMeasurementType type,
    ProgressRange range,
  ) async {
    bodyLoads++;
    return Success(
      BodyMeasurementSeries(type: type, range: range, measurements: const []),
    );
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
