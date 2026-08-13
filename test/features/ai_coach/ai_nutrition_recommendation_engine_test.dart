import 'package:fittrack/features/ai_coach/data/services/ai_nutrition_recommendation_engine.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = AiNutritionRecommendationEngine();
  final nutrition = AiNutritionContext(
    date: DateTime(2026, 8, 13),
    calories: AiNutrientBalance(target: 2200, consumed: 1600, remaining: 600),
    protein: AiNutrientBalance(target: 160, consumed: 120, remaining: 40),
    carbohydrate: AiNutrientBalance(target: 250, consumed: 195, remaining: 55),
    fat: AiNutrientBalance(target: 70, consumed: 55, remaining: 15),
    hasLoggedFood: true,
  );

  test(
    'tek besin adayları yalnız katalogdan gelir ve hedefe göre sıralanır',
    () {
      final result = engine.build(
        kind: AiNutritionRecommendationKind.singleFood,
        nutrition: nutrition,
        foods: _foods,
        requestedTarget: const AiRequestedNutritionTarget(proteinG: 30),
      );

      expect(result.candidates, isNotEmpty);
      expect(
        result.candidates.map((item) => item.foodId).toSet(),
        everyElement(isIn(_foods.map((food) => food.id))),
      );
      expect(result.candidates.first.name, 'Tavuk Göğsü');
      expect(result.candidates.first.values.proteinG, closeTo(31, 0.01));
    },
  );

  test('öğün kombinasyonlarını deterministic score ile sıralar', () {
    final result = engine.build(
      kind: AiNutritionRecommendationKind.meal,
      nutrition: nutrition,
      foods: _foods,
      requestedTarget: const AiRequestedNutritionTarget(
        calories: 600,
        proteinG: 40,
        carbohydrateG: 55,
      ),
    );

    expect(result.mealOptions, isNotEmpty);
    expect(result.mealOptions.first.items, hasLength(greaterThanOrEqualTo(2)));
    expect(
      result.mealOptions.first.score,
      lessThanOrEqualTo(result.mealOptions.last.score),
    );
  });

  test('evdeki yiyecek filtresi katalog dışına çıkmaz', () {
    final result = engine.build(
      kind: AiNutritionRecommendationKind.meal,
      nutrition: nutrition,
      foods: _foods,
      availableFoodQueries: const ['yumurta', 'yogurt', 'tavuk'],
    );

    expect(result.restrictedToAvailableFoods, isTrue);
    expect(
      result.candidates.map((item) => item.name),
      everyElement(isIn(['Yumurta', 'Yoğurt', 'Tavuk Göğsü'])),
    );
  });

  test('macro overage işaretlenir', () {
    final result = engine.build(
      kind: AiNutritionRecommendationKind.singleFood,
      nutrition: nutrition,
      foods: _foods,
      requestedTarget: const AiRequestedNutritionTarget(calories: 50),
    );
    expect(result.candidates.any((item) => item.exceedsTarget), isTrue);
  });

  test('boş katalog güvenli empty context üretir', () {
    final result = engine.build(
      kind: AiNutritionRecommendationKind.meal,
      nutrition: nutrition,
      foods: const [],
    );
    expect(result.catalogWasEmpty, isTrue);
    expect(result.candidates, isEmpty);
    expect(result.mealOptions, isEmpty);
  });
}

const _foods = [
  FoodItem(
    id: 'chicken',
    name: 'Tavuk Göğsü',
    source: 'public',
    servingQuantity: 100,
    servingUnit: 'g',
    calories: 165,
    proteinG: 31,
    carbohydrateG: 0,
    fatG: 3.6,
    isFavorite: false,
  ),
  FoodItem(
    id: 'rice',
    name: 'Pirinç',
    source: 'public',
    servingQuantity: 100,
    servingUnit: 'g',
    calories: 130,
    proteinG: 2.7,
    carbohydrateG: 28,
    fatG: 0.3,
    isFavorite: false,
  ),
  FoodItem(
    id: 'yogurt',
    name: 'Yoğurt',
    source: 'public',
    servingQuantity: 100,
    servingUnit: 'g',
    calories: 61,
    proteinG: 3.5,
    carbohydrateG: 4.7,
    fatG: 3.3,
    isFavorite: false,
  ),
  FoodItem(
    id: 'egg',
    name: 'Yumurta',
    source: 'public',
    servingQuantity: 1,
    servingUnit: 'adet',
    calories: 78,
    proteinG: 6.3,
    carbohydrateG: 0.6,
    fatG: 5.3,
    isFavorite: false,
  ),
];
