import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/nutrition/data/services/nutrition_service.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:fittrack/features/nutrition/domain/repositories/nutrition_repository.dart';

class SupabaseNutritionRepository extends RepositoryBase
    implements NutritionRepository {
  const SupabaseNutritionRepository(this._service);

  final NutritionDataSource _service;

  @override
  Future<Result<NutritionDay>> loadDay(DateTime date) {
    return guard(() async {
      final raw = await _service.loadDay(date);
      final entries = raw.entries.map(_mapEntry).toList(growable: false);
      final mealTypes = raw.mealTypes.map(_mapMealType).toList();
      mealTypes.sort((first, second) {
        final byOrder = first.sortOrder.compareTo(second.sortOrder);
        return byOrder != 0 ? byOrder : first.name.compareTo(second.name);
      });

      return NutritionDay(
        date: DateTime(date.year, date.month, date.day),
        targets: NutritionTargets(
          calories: _integer(raw.targets?['daily_calorie_target']),
          proteinG: _number(raw.targets?['protein_target_g']),
          carbohydrateG: _number(raw.targets?['carbohydrate_target_g']),
          fatG: _number(raw.targets?['fat_target_g']),
        ),
        meals: mealTypes
            .map(
              (type) => NutritionMeal(
                type: type,
                entries: entries
                    .where((entry) => entry.mealTypeId == type.id)
                    .toList(growable: false),
              ),
            )
            .toList(growable: false),
      );
    });
  }

  @override
  Future<Result<FoodCatalog>> loadCatalog() {
    return guard(() async {
      final raw = await _service.loadCatalog();
      return FoodCatalog(
        foods: raw.foods
            .map(
              (food) => _mapFood(
                food,
                isFavorite: raw.favoriteFoodIds.contains(food['id']),
              ),
            )
            .toList(growable: false),
      );
    });
  }

  @override
  Future<Result<void>> addFoodEntry(AddFoodEntryInput input) {
    return guard(() {
      final values = input.food.valuesFor(input.quantity);
      return _service.addFoodEntry(
        NutritionEntryDraft(
          date: input.date,
          mealTypeId: input.mealTypeId,
          foodId: input.food.id,
          foodName: input.food.name,
          quantity: input.quantity,
          unit: input.food.servingUnit,
          values: values,
        ),
      );
    });
  }

  @override
  Future<Result<void>> setFavorite(String foodId, bool isFavorite) {
    return guard(() => _service.setFavorite(foodId, isFavorite));
  }

  @override
  Future<Result<void>> updateFoodEntry(UpdateFoodEntryInput input) {
    return guard(() {
      return _service.updateFoodEntry(
        input.entry.id,
        NutritionEntryUpdate(
          quantity: input.quantity,
          values: input.entry.valuesFor(input.quantity),
        ),
      );
    });
  }

  @override
  Future<Result<void>> deleteFoodEntry(String entryId) {
    return guard(() => _service.deleteFoodEntry(entryId));
  }

  @override
  Future<Result<void>> repeatFoodEntry(RepeatFoodEntryInput input) {
    return guard(() {
      return _service.addFoodEntry(
        NutritionEntryDraft(
          date: input.date,
          mealTypeId: input.mealTypeId,
          foodId: input.entry.foodId,
          foodName: input.entry.foodName,
          quantity: input.entry.quantity,
          unit: input.entry.unit,
          values: input.entry.values,
        ),
      );
    });
  }

  @override
  Future<Result<FoodItem>> createCustomFood(CustomFoodInput input) {
    return guard(() async {
      return _mapFood(await _service.createCustomFood(input));
    });
  }

  static MealType _mapMealType(Map<String, dynamic> raw) {
    return MealType(
      id: raw['id'] as String,
      name: raw['name'] as String,
      sortOrder: _integer(raw['sort_order']),
    );
  }

  static FoodEntry _mapEntry(Map<String, dynamic> raw) {
    return FoodEntry(
      id: raw['id'] as String,
      mealTypeId: raw['meal_type_id'] as String,
      foodId: raw['food_id'] as String?,
      foodName: raw['food_name_snapshot'] as String,
      quantity: _number(raw['quantity']),
      unit: raw['unit_snapshot'] as String,
      values: NutritionValues(
        calories: _number(raw['calories_snapshot']),
        proteinG: _number(raw['protein_g_snapshot']),
        carbohydrateG: _number(raw['carbohydrate_g_snapshot']),
        fatG: _number(raw['fat_g_snapshot']),
      ),
      loggedAt: DateTime.parse(raw['logged_at'] as String).toLocal(),
    );
  }

  static FoodItem _mapFood(
    Map<String, dynamic> raw, {
    bool isFavorite = false,
  }) {
    return FoodItem(
      id: raw['id'] as String,
      name: raw['name'] as String,
      brand: raw['brand'] as String?,
      source: raw['source'] as String,
      servingQuantity: _number(raw['serving_quantity']),
      servingUnit: raw['serving_unit'] as String,
      calories: _number(raw['calories']),
      proteinG: _number(raw['protein_g']),
      carbohydrateG: _number(raw['carbohydrate_g']),
      fatG: _number(raw['fat_g']),
      isFavorite: isFavorite,
    );
  }

  static double _number(Object? value) => (value as num?)?.toDouble() ?? 0;

  static int _integer(Object? value) => (value as num?)?.round() ?? 0;
}
