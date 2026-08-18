import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:fittrack/features/nutrition/domain/repositories/nutrition_repository.dart';
import 'package:fittrack/features/nutrition/presentation/controllers/nutrition_action_controller.dart';
import 'package:fittrack/features/nutrition/presentation/providers/nutrition_providers.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'entry mutationlari nutrition ve dashboard verilerini yeniler',
    () async {
      final nutritionRepository = _FakeRepository();
      final dashboardRepository = _FakeDashboardRepository();
      var progressLoads = 0;
      var gamificationLoads = 0;
      final container = ProviderContainer(
        overrides: [
          nutritionRepositoryProvider.overrideWithValue(nutritionRepository),
          dashboardRepositoryProvider.overrideWithValue(dashboardRepository),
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
      final nutritionSubscription = container.listen(
        nutritionDayProvider,
        (previous, next) {},
        fireImmediately: true,
      );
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
      addTearDown(nutritionSubscription.close);
      addTearDown(dashboardSubscription.close);
      addTearDown(progressSubscription.close);
      addTearDown(gamificationSubscription.close);
      await container.read(nutritionDayProvider.future);
      await container.read(dashboardSummaryProvider.future);
      await container.read(progressSummaryProvider.future);
      await container.read(gamificationSummaryProvider.future);
      await container.read(nutritionActionControllerProvider.future);

      final controller = container.read(
        nutritionActionControllerProvider.notifier,
      );
      await controller.updateFoodEntry(
        UpdateFoodEntryInput(entry: _entry, quantity: 100),
      );
      await container.pump();
      await container.read(nutritionDayProvider.future);
      await container.read(dashboardSummaryProvider.future);
      await container.read(progressSummaryProvider.future);
      await container.read(gamificationSummaryProvider.future);

      await controller.addFoodEntry(
        AddFoodEntryInput(
          date: _day.date,
          mealTypeId: 'meal-1',
          food: _food,
          quantity: 100,
        ),
      );
      await container.read(nutritionDayProvider.future);
      await container.read(dashboardSummaryProvider.future);
      await container.read(progressSummaryProvider.future);
      await container.read(gamificationSummaryProvider.future);

      await controller.repeatFoodEntry(
        RepeatFoodEntryInput(
          date: _day.date,
          mealTypeId: 'meal-1',
          entry: _entry,
        ),
      );
      await container.read(nutritionDayProvider.future);
      await container.read(dashboardSummaryProvider.future);
      await container.read(progressSummaryProvider.future);
      await container.read(gamificationSummaryProvider.future);

      await controller.deleteFoodEntry(_entry.id);
      await container.read(nutritionDayProvider.future);
      await container.read(dashboardSummaryProvider.future);
      await container.read(progressSummaryProvider.future);
      await container.read(gamificationSummaryProvider.future);

      expect(nutritionRepository.dayLoads, 5);
      expect(dashboardRepository.loads, 5);
      expect(progressLoads, 5);
      expect(gamificationLoads, 5);
    },
  );

  test('basarisiz entry mutation gamification verisini yenilemez', () async {
    final repository = _FakeRepository(
      mutationResult: const Failure(DatabaseException('Kayıt başarısız.')),
    );
    var loads = 0;
    final container = ProviderContainer(
      overrides: [
        nutritionRepositoryProvider.overrideWithValue(repository),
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
    await container.read(nutritionActionControllerProvider.future);

    final saved = await container
        .read(nutritionActionControllerProvider.notifier)
        .updateFoodEntry(UpdateFoodEntryInput(entry: _entry, quantity: 100));
    await container.pump();

    expect(saved, isFalse);
    expect(loads, 1);
  });
}

const _values = NutritionValues(
  calories: 190,
  proteinG: 6.5,
  carbohydrateG: 34,
  fatG: 3.5,
);

final _entry = FoodEntry(
  id: 'entry-1',
  mealTypeId: 'meal-1',
  foodId: 'food-1',
  foodName: 'Yulaf Ezmesi',
  quantity: 50,
  unit: 'g',
  values: _values,
  loggedAt: DateTime.utc(2026, 8, 11),
);

final _day = NutritionDay(
  date: DateTime(2026, 8, 11),
  targets: const NutritionTargets(
    calories: 2200,
    proteinG: 150,
    carbohydrateG: 230,
    fatG: 70,
  ),
  meals: const [],
);

const _food = FoodItem(
  id: 'food-1',
  name: 'Yulaf Ezmesi',
  source: 'public',
  servingQuantity: 100,
  servingUnit: 'g',
  calories: 380,
  proteinG: 13,
  carbohydrateG: 68,
  fatG: 7,
  isFavorite: false,
);

const _dashboard = DashboardSummary(
  displayName: 'QA',
  calorieTarget: 2200,
  consumedCalories: 190,
  proteinTarget: 150,
  consumedProtein: 6.5,
  carbohydrateTarget: 230,
  consumedCarbohydrate: 34,
  fatTarget: 70,
  consumedFat: 3.5,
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

class _FakeRepository implements NutritionRepository {
  _FakeRepository({this.mutationResult = const Success(null)});

  final Result<void> mutationResult;
  var dayLoads = 0;

  @override
  Future<Result<void>> addFoodEntry(AddFoodEntryInput input) async =>
      mutationResult;

  @override
  Future<Result<FoodItem>> createCustomFood(CustomFoodInput input) {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> deleteFoodEntry(String entryId) async => mutationResult;

  @override
  Future<Result<FoodCatalog>> loadCatalog() {
    throw UnimplementedError();
  }

  @override
  Future<Result<NutritionDay>> loadDay(DateTime date) async {
    dayLoads++;
    return Success(_day);
  }

  @override
  Future<Result<void>> repeatFoodEntry(RepeatFoodEntryInput input) async =>
      mutationResult;

  @override
  Future<Result<void>> setFavorite(String foodId, bool isFavorite) async =>
      const Success(null);

  @override
  Future<Result<void>> updateFoodEntry(UpdateFoodEntryInput input) async =>
      mutationResult;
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
