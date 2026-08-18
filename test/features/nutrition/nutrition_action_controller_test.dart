import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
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
      final container = ProviderContainer(
        overrides: [
          nutritionRepositoryProvider.overrideWithValue(nutritionRepository),
          dashboardRepositoryProvider.overrideWithValue(dashboardRepository),
          progressSummaryProvider.overrideWith((ref) async {
            progressLoads++;
            return _progress;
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
      addTearDown(nutritionSubscription.close);
      addTearDown(dashboardSubscription.close);
      addTearDown(progressSubscription.close);
      await container.read(nutritionDayProvider.future);
      await container.read(dashboardSummaryProvider.future);
      await container.read(progressSummaryProvider.future);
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

      expect(nutritionRepository.dayLoads, 2);
      expect(dashboardRepository.loads, 2);
      expect(progressLoads, 2);
    },
  );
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

class _FakeRepository implements NutritionRepository {
  var dayLoads = 0;

  @override
  Future<Result<void>> addFoodEntry(AddFoodEntryInput input) async =>
      const Success(null);

  @override
  Future<Result<FoodItem>> createCustomFood(CustomFoodInput input) {
    throw UnimplementedError();
  }

  @override
  Future<Result<void>> deleteFoodEntry(String entryId) async =>
      const Success(null);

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
      const Success(null);

  @override
  Future<Result<void>> setFavorite(String foodId, bool isFavorite) async =>
      const Success(null);

  @override
  Future<Result<void>> updateFoodEntry(UpdateFoodEntryInput input) async =>
      const Success(null);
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
