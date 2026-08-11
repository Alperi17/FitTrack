import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/nutrition/data/repositories/supabase_nutrition_repository.dart';
import 'package:fittrack/features/nutrition/data/services/nutrition_service.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'gunluk kayitlari ogunlere ayirir ve toplam makrolari hesaplar',
    () async {
      final service = _FakeNutritionDataSource();
      final repository = SupabaseNutritionRepository(service);

      final result = await repository.loadDay(DateTime(2026, 8, 11));

      expect(result, isA<Success<NutritionDay>>());
      final day = (result as Success<NutritionDay>).data;
      expect(day.meals, hasLength(2));
      expect(day.meals.first.type.name, 'Kahvaltı');
      expect(day.meals.first.entries.single.foodName, 'Yulaf Ezmesi');
      expect(day.meals.last.entries, isEmpty);
      expect(day.totals.calories, 190);
      expect(day.totals.proteinG, 6.5);
      expect(day.targets.calories, 2200);
    },
  );

  test('katalogda favori yiyecekleri isaretler', () async {
    final service = _FakeNutritionDataSource();
    final repository = SupabaseNutritionRepository(service);

    final result = await repository.loadCatalog();

    final foods = (result as Success<FoodCatalog>).data.foods;
    expect(foods, hasLength(2));
    expect(foods.first.name, 'Yulaf Ezmesi');
    expect(foods.first.isFavorite, isTrue);
    expect(foods.last.isFavorite, isFalse);
  });

  test('miktara gore snapshot degerlerini olceklendirir', () async {
    final service = _FakeNutritionDataSource();
    final repository = SupabaseNutritionRepository(service);
    const food = FoodItem(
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

    final result = await repository.addFoodEntry(
      AddFoodEntryInput(
        date: DateTime(2026, 8, 11),
        mealTypeId: 'meal-1',
        food: food,
        quantity: 150,
      ),
    );

    expect(result, isA<Success<void>>());
    final draft = service.addedEntry!;
    expect(draft.quantity, 150);
    expect(draft.unit, 'g');
    expect(draft.values.calories, 570);
    expect(draft.values.proteinG, 19.5);
    expect(draft.values.carbohydrateG, 102);
    expect(draft.values.fatG, 10.5);
  });

  test('favori degisikligini veri kaynagina aktarir', () async {
    final service = _FakeNutritionDataSource();
    final repository = SupabaseNutritionRepository(service);

    final result = await repository.setFavorite('food-2', true);

    expect(result, isA<Success<void>>());
    expect(service.favoriteFoodId, 'food-2');
    expect(service.favoriteValue, isTrue);

    await repository.setFavorite('food-2', false);
    expect(service.favoriteValue, isFalse);
  });

  test('food entry miktarini ve snapshot degerlerini gunceller', () async {
    final service = _FakeNutritionDataSource();
    final repository = SupabaseNutritionRepository(service);

    final result = await repository.updateFoodEntry(
      UpdateFoodEntryInput(entry: _entry(), quantity: 100),
    );

    expect(result, isA<Success<void>>());
    expect(service.updatedEntryId, 'entry-1');
    expect(service.updatedEntry!.quantity, 100);
    expect(service.updatedEntry!.values.calories, 380);
    expect(service.updatedEntry!.values.proteinG, 13);
  });

  test('food entry silme islemini veri kaynagina aktarir', () async {
    final service = _FakeNutritionDataSource();
    final repository = SupabaseNutritionRepository(service);

    final result = await repository.deleteFoodEntry('entry-1');

    expect(result, isA<Success<void>>());
    expect(service.deletedEntryId, 'entry-1');
  });

  test('hizli tekrar ekleme mevcut snapshot degerlerini korur', () async {
    final service = _FakeNutritionDataSource();
    final repository = SupabaseNutritionRepository(service);

    final result = await repository.repeatFoodEntry(
      RepeatFoodEntryInput(
        date: DateTime(2026, 8, 12),
        mealTypeId: 'meal-2',
        entry: _entry(),
      ),
    );

    expect(result, isA<Success<void>>());
    expect(service.addedEntry!.foodId, 'food-1');
    expect(service.addedEntry!.mealTypeId, 'meal-2');
    expect(service.addedEntry!.quantity, 50);
    expect(service.addedEntry!.values.calories, 190);
  });

  test('custom food olusturma sonucunu domain modeline esler', () async {
    final service = _FakeNutritionDataSource();
    final repository = SupabaseNutritionRepository(service);
    const input = CustomFoodInput(
      name: 'Ev Yapımı Smoothie',
      servingQuantity: 300,
      servingUnit: 'ml',
      calories: 240,
      proteinG: 12,
      carbohydrateG: 32,
      fatG: 7,
    );

    final result = await repository.createCustomFood(input);

    expect(result, isA<Success<FoodItem>>());
    final food = (result as Success<FoodItem>).data;
    expect(food.name, input.name);
    expect(food.source, 'custom');
    expect(food.servingQuantity, 300);
    expect(food.isFavorite, isFalse);
    expect(service.customFoodInput, same(input));
  });
}

FoodEntry _entry() {
  return FoodEntry(
    id: 'entry-1',
    mealTypeId: 'meal-1',
    foodId: 'food-1',
    foodName: 'Yulaf Ezmesi',
    quantity: 50,
    unit: 'g',
    values: const NutritionValues(
      calories: 190,
      proteinG: 6.5,
      carbohydrateG: 34,
      fatG: 3.5,
    ),
    loggedAt: DateTime.utc(2026, 8, 11, 8),
  );
}

class _FakeNutritionDataSource implements NutritionDataSource {
  NutritionEntryDraft? addedEntry;
  String? updatedEntryId;
  NutritionEntryUpdate? updatedEntry;
  String? deletedEntryId;
  CustomFoodInput? customFoodInput;
  String? favoriteFoodId;
  bool? favoriteValue;

  @override
  Future<NutritionDayRawData> loadDay(DateTime date) async {
    return NutritionDayRawData(
      targets: {
        'daily_calorie_target': 2200,
        'protein_target_g': 150,
        'carbohydrate_target_g': 230,
        'fat_target_g': 70,
      },
      mealTypes: const [
        {'id': 'meal-2', 'name': 'Öğle', 'sort_order': 2},
        {'id': 'meal-1', 'name': 'Kahvaltı', 'sort_order': 1},
      ],
      entries: const [
        {
          'id': 'entry-1',
          'meal_type_id': 'meal-1',
          'food_id': 'food-1',
          'food_name_snapshot': 'Yulaf Ezmesi',
          'quantity': 50,
          'unit_snapshot': 'g',
          'calories_snapshot': 190,
          'protein_g_snapshot': 6.5,
          'carbohydrate_g_snapshot': 34,
          'fat_g_snapshot': 3.5,
          'logged_at': '2026-08-11T08:00:00Z',
        },
      ],
    );
  }

  @override
  Future<FoodCatalogRawData> loadCatalog() async {
    return FoodCatalogRawData(
      foods: const [
        {
          'id': 'food-1',
          'name': 'Yulaf Ezmesi',
          'brand': null,
          'source': 'public',
          'serving_quantity': 100,
          'serving_unit': 'g',
          'calories': 380,
          'protein_g': 13,
          'carbohydrate_g': 68,
          'fat_g': 7,
        },
        {
          'id': 'food-2',
          'name': 'Süt',
          'brand': null,
          'source': 'custom',
          'serving_quantity': 200,
          'serving_unit': 'ml',
          'calories': 120,
          'protein_g': 6,
          'carbohydrate_g': 9,
          'fat_g': 6,
        },
      ],
      favoriteFoodIds: const {'food-1'},
    );
  }

  @override
  Future<void> addFoodEntry(NutritionEntryDraft input) async {
    addedEntry = input;
  }

  @override
  Future<void> updateFoodEntry(
    String entryId,
    NutritionEntryUpdate input,
  ) async {
    updatedEntryId = entryId;
    updatedEntry = input;
  }

  @override
  Future<void> deleteFoodEntry(String entryId) async {
    deletedEntryId = entryId;
  }

  @override
  Future<Map<String, dynamic>> createCustomFood(CustomFoodInput input) async {
    customFoodInput = input;
    return {
      'id': 'custom-food-1',
      'name': input.name,
      'brand': null,
      'source': 'custom',
      'serving_quantity': input.servingQuantity,
      'serving_unit': input.servingUnit,
      'calories': input.calories,
      'protein_g': input.proteinG,
      'carbohydrate_g': input.carbohydrateG,
      'fat_g': input.fatG,
    };
  }

  @override
  Future<void> setFavorite(String foodId, bool isFavorite) async {
    favoriteFoodId = foodId;
    favoriteValue = isFavorite;
  }
}
