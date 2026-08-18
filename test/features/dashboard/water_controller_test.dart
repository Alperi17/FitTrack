import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:fittrack/features/dashboard/presentation/controllers/water_controller.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'basarili su kaydi dashboard ve gamification verisini yeniler',
    () async {
      final repository = _Repository(const Success(null));
      var gamificationLoads = 0;
      final container = _container(repository, () => gamificationLoads++);
      addTearDown(container.dispose);
      final subscriptions = _listen(container);
      addTearDown(() {
        for (final subscription in subscriptions) {
          subscription.close();
        }
      });
      await container.read(dashboardSummaryProvider.future);
      await container.read(gamificationSummaryProvider.future);
      await container.read(waterControllerProvider.future);

      await container.read(waterControllerProvider.notifier).add(250);
      await container.read(dashboardSummaryProvider.future);
      await container.read(gamificationSummaryProvider.future);

      expect(repository.adds, 1);
      expect(repository.loads, 2);
      expect(gamificationLoads, 2);
    },
  );

  test('basarisiz su kaydi gamification verisini yenilemez', () async {
    final repository = _Repository(
      const Failure(DatabaseException('Su eklenemedi.')),
    );
    var gamificationLoads = 0;
    final container = _container(repository, () => gamificationLoads++);
    addTearDown(container.dispose);
    final subscription = container.listen(
      gamificationSummaryProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    await container.read(gamificationSummaryProvider.future);
    await container.read(waterControllerProvider.future);

    await container.read(waterControllerProvider.notifier).add(250);
    await container.pump();

    expect(gamificationLoads, 1);
  });
}

ProviderContainer _container(_Repository repository, void Function() onLoad) {
  return ProviderContainer(
    overrides: [
      dashboardRepositoryProvider.overrideWithValue(repository),
      gamificationSummaryProvider.overrideWith((ref) async {
        onLoad();
        return _gamification;
      }),
    ],
  );
}

List<ProviderSubscription<Object?>> _listen(ProviderContainer container) => [
  container.listen<AsyncValue<DashboardSummary>>(
    dashboardSummaryProvider,
    (previous, next) {},
    fireImmediately: true,
  ),
  container.listen<AsyncValue<GamificationSummary>>(
    gamificationSummaryProvider,
    (previous, next) {},
    fireImmediately: true,
  ),
];

class _Repository implements DashboardRepository {
  _Repository(this.addResult);

  final Result<void> addResult;
  var adds = 0;
  var loads = 0;

  @override
  Future<Result<void>> addWater(int amountMl) async {
    adds++;
    return addResult;
  }

  @override
  Future<Result<DashboardSummary>> loadDashboard() async {
    loads++;
    return const Success(_dashboard);
  }
}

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
  waterTargetMl: 2500,
  consumedWaterMl: 0,
  todayWorkoutProgramDayId: null,
  todayWorkoutTitle: null,
  todayWorkoutExerciseCount: 0,
  currentWeightKg: null,
  targetWeightKg: null,
  completedWorkoutsThisWeek: 0,
);
