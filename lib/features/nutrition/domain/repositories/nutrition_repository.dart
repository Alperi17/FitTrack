import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';

abstract interface class NutritionRepository {
  Future<Result<NutritionDay>> loadDay(DateTime date);

  Future<Result<FoodCatalog>> loadCatalog();

  Future<Result<void>> addFoodEntry(AddFoodEntryInput input);

  Future<Result<void>> updateFoodEntry(UpdateFoodEntryInput input);

  Future<Result<void>> deleteFoodEntry(String entryId);

  Future<Result<void>> repeatFoodEntry(RepeatFoodEntryInput input);

  Future<Result<FoodItem>> createCustomFood(CustomFoodInput input);

  Future<Result<void>> setFavorite(String foodId, bool isFavorite);
}
