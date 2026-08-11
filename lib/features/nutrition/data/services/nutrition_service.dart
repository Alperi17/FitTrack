import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NutritionDayRawData {
  const NutritionDayRawData({
    required this.targets,
    required this.mealTypes,
    required this.entries,
  });

  final Map<String, dynamic>? targets;
  final List<Map<String, dynamic>> mealTypes;
  final List<Map<String, dynamic>> entries;
}

class FoodCatalogRawData {
  const FoodCatalogRawData({
    required this.foods,
    required this.favoriteFoodIds,
  });

  final List<Map<String, dynamic>> foods;
  final Set<String> favoriteFoodIds;
}

abstract interface class NutritionDataSource {
  Future<NutritionDayRawData> loadDay(DateTime date);

  Future<FoodCatalogRawData> loadCatalog();

  Future<void> addFoodEntry(NutritionEntryDraft input);

  Future<void> updateFoodEntry(String entryId, NutritionEntryUpdate input);

  Future<void> deleteFoodEntry(String entryId);

  Future<Map<String, dynamic>> createCustomFood(CustomFoodInput input);

  Future<void> setFavorite(String foodId, bool isFavorite);
}

class NutritionService implements NutritionDataSource {
  const NutritionService(this._client);

  final SupabaseClient _client;

  @override
  Future<NutritionDayRawData> loadDay(DateTime date) async {
    final user = _requireUser();
    final dateKey = _dateKey(date);
    final targets = await _client
        .from('user_targets')
        .select(
          'daily_calorie_target, protein_target_g, '
          'carbohydrate_target_g, fat_target_g',
        )
        .eq('user_id', user.id)
        .maybeSingle();
    final mealTypes = await _client
        .from('meal_types')
        .select('id, name, sort_order')
        .eq('is_active', true)
        .order('sort_order')
        .order('name');
    final entries = await _client
        .from('food_entries')
        .select(
          'id, meal_type_id, food_id, food_name_snapshot, quantity, '
          'unit_snapshot, '
          'calories_snapshot, protein_g_snapshot, carbohydrate_g_snapshot, '
          'fat_g_snapshot, logged_at',
        )
        .eq('user_id', user.id)
        .eq('entry_date', dateKey)
        .order('logged_at');

    return NutritionDayRawData(
      targets: targets,
      mealTypes: mealTypes,
      entries: entries,
    );
  }

  @override
  Future<FoodCatalogRawData> loadCatalog() async {
    final user = _requireUser();
    final foods = await _client
        .from('foods')
        .select(
          'id, name, brand, source, serving_quantity, serving_unit, '
          'calories, protein_g, carbohydrate_g, fat_g',
        )
        .eq('is_active', true)
        .order('name');
    final favorites = await _client
        .from('favorite_foods')
        .select('food_id')
        .eq('user_id', user.id);

    return FoodCatalogRawData(
      foods: foods,
      favoriteFoodIds: favorites.map((row) => row['food_id'] as String).toSet(),
    );
  }

  @override
  Future<void> addFoodEntry(NutritionEntryDraft input) async {
    final user = _requireUser();
    await _client.from('food_entries').insert({
      'user_id': user.id,
      'meal_type_id': input.mealTypeId,
      'food_id': input.foodId,
      'entry_date': _dateKey(input.date),
      'food_name_snapshot': input.foodName,
      'quantity': input.quantity,
      'unit_snapshot': input.unit,
      'calories_snapshot': input.values.calories,
      'protein_g_snapshot': input.values.proteinG,
      'carbohydrate_g_snapshot': input.values.carbohydrateG,
      'fat_g_snapshot': input.values.fatG,
    });
  }

  @override
  Future<void> updateFoodEntry(
    String entryId,
    NutritionEntryUpdate input,
  ) async {
    final user = _requireUser();
    await _client
        .from('food_entries')
        .update({
          'quantity': input.quantity,
          'calories_snapshot': input.values.calories,
          'protein_g_snapshot': input.values.proteinG,
          'carbohydrate_g_snapshot': input.values.carbohydrateG,
          'fat_g_snapshot': input.values.fatG,
        })
        .eq('id', entryId)
        .eq('user_id', user.id)
        .select('id')
        .single();
  }

  @override
  Future<void> deleteFoodEntry(String entryId) async {
    final user = _requireUser();
    await _client
        .from('food_entries')
        .delete()
        .eq('id', entryId)
        .eq('user_id', user.id)
        .select('id')
        .single();
  }

  @override
  Future<Map<String, dynamic>> createCustomFood(CustomFoodInput input) async {
    final user = _requireUser();
    return _client
        .from('foods')
        .insert({
          'user_id': user.id,
          'name': input.name.trim(),
          'source': 'custom',
          'serving_quantity': input.servingQuantity,
          'serving_unit': input.servingUnit,
          'calories': input.calories,
          'protein_g': input.proteinG,
          'carbohydrate_g': input.carbohydrateG,
          'fat_g': input.fatG,
        })
        .select(
          'id, name, brand, source, serving_quantity, serving_unit, '
          'calories, protein_g, carbohydrate_g, fat_g',
        )
        .single();
  }

  @override
  Future<void> setFavorite(String foodId, bool isFavorite) async {
    final user = _requireUser();
    if (isFavorite) {
      await _client.from('favorite_foods').insert({
        'user_id': user.id,
        'food_id': foodId,
      });
      return;
    }
    await _client
        .from('favorite_foods')
        .delete()
        .eq('user_id', user.id)
        .eq('food_id', foodId);
  }

  User _requireUser() {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Oturum bulunamadi.');
    return user;
  }

  String _dateKey(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}
