import 'dart:math' as math;

import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';

class AiNutritionRecommendationEngine {
  const AiNutritionRecommendationEngine();

  AiNutritionRecommendationContext build({
    required AiNutritionRecommendationKind kind,
    required AiNutritionContext nutrition,
    required List<FoodItem> foods,
    AiRequestedNutritionTarget? requestedTarget,
    List<String> availableFoodQueries = const [],
  }) {
    final target = _target(nutrition, requestedTarget);
    final filtered = availableFoodQueries.isEmpty
        ? foods
        : foods
              .where((food) {
                final name = _normalize(food.name);
                return availableFoodQueries.any(
                  (query) => name.contains(_normalize(query)),
                );
              })
              .toList(growable: false);
    final candidates = _singleFoodCandidates(filtered, target);
    final mealOptions = kind == AiNutritionRecommendationKind.meal
        ? _mealOptions(candidates, target)
        : const <AiMealOptionContext>[];
    return AiNutritionRecommendationContext(
      kind: kind,
      target: target,
      candidates: candidates.take(5).toList(growable: false),
      mealOptions: mealOptions.take(5).toList(growable: false),
      catalogWasEmpty: foods.isEmpty,
      restrictedToAvailableFoods: availableFoodQueries.isNotEmpty,
    );
  }

  AiRequestedNutritionTarget _target(
    AiNutritionContext nutrition,
    AiRequestedNutritionTarget? requested,
  ) {
    return AiRequestedNutritionTarget(
      calories:
          requested?.calories ?? math.max(0, nutrition.calories.remaining),
      proteinG: requested?.proteinG ?? math.max(0, nutrition.protein.remaining),
      carbohydrateG:
          requested?.carbohydrateG ??
          math.max(0, nutrition.carbohydrate.remaining),
      fatG: requested?.fatG ?? math.max(0, nutrition.fat.remaining),
    );
  }

  List<AiFoodCandidateContext> _singleFoodCandidates(
    List<FoodItem> foods,
    AiRequestedNutritionTarget target,
  ) {
    final candidates = <AiFoodCandidateContext>[];
    for (final food in foods) {
      for (final multiplier in const [0.5, 1.0, 1.5, 2.0]) {
        final quantity = food.servingQuantity * multiplier;
        final values = food.valuesFor(quantity);
        final macro = _macro(values);
        candidates.add(
          AiFoodCandidateContext(
            foodId: food.id,
            name: food.name,
            quantity: quantity,
            unit: food.servingUnit,
            values: macro,
            score: _score(macro, target),
            exceedsTarget: _exceeds(macro, target),
          ),
        );
      }
    }
    candidates.sort((first, second) => first.score.compareTo(second.score));
    final uniqueFoods = <String>{};
    return candidates
        .where((candidate) => uniqueFoods.add(candidate.foodId))
        .take(12)
        .toList(growable: false);
  }

  List<AiMealOptionContext> _mealOptions(
    List<AiFoodCandidateContext> candidates,
    AiRequestedNutritionTarget target,
  ) {
    final options = <AiMealOptionContext>[];
    final pool = candidates.take(10).toList(growable: false);
    for (var first = 0; first < pool.length; first++) {
      for (var second = first + 1; second < pool.length; second++) {
        _addOption(options, [pool[first], pool[second]], target);
        for (var third = second + 1; third < pool.length; third++) {
          _addOption(options, [pool[first], pool[second], pool[third]], target);
        }
      }
    }
    options.sort((first, second) => first.score.compareTo(second.score));
    return options;
  }

  void _addOption(
    List<AiMealOptionContext> options,
    List<AiFoodCandidateContext> items,
    AiRequestedNutritionTarget target,
  ) {
    final totals = AiMacroValuesContext(
      calories: items.fold(0, (sum, item) => sum + item.values.calories),
      proteinG: items.fold(0, (sum, item) => sum + item.values.proteinG),
      carbohydrateG: items.fold(
        0,
        (sum, item) => sum + item.values.carbohydrateG,
      ),
      fatG: items.fold(0, (sum, item) => sum + item.values.fatG),
    );
    options.add(
      AiMealOptionContext(
        items: items,
        totals: totals,
        score: _score(totals, target),
        exceedsTarget: _exceeds(totals, target),
      ),
    );
  }

  double _score(
    AiMacroValuesContext values,
    AiRequestedNutritionTarget target,
  ) {
    final protein = _relativeError(values.proteinG, target.proteinG);
    final calories = _relativeError(values.calories, target.calories);
    final carbs = _relativeError(values.carbohydrateG, target.carbohydrateG);
    final fat = _relativeError(values.fatG, target.fatG);
    return _round(protein * 0.45 + calories * 0.3 + carbs * 0.15 + fat * 0.1);
  }

  double _relativeError(double actual, double? target) {
    if (target == null || target <= 0) return actual > 0 ? 0.25 : 0;
    final base = (actual - target).abs() / target;
    final overagePenalty = actual > target
        ? (actual - target) / target * 0.35
        : 0;
    return base + overagePenalty;
  }

  bool _exceeds(
    AiMacroValuesContext values,
    AiRequestedNutritionTarget target,
  ) {
    return _over(values.calories, target.calories) ||
        _over(values.proteinG, target.proteinG) ||
        _over(values.carbohydrateG, target.carbohydrateG) ||
        _over(values.fatG, target.fatG);
  }

  bool _over(double actual, double? target) =>
      target != null && target > 0 && actual > target * 1.1;

  AiMacroValuesContext _macro(NutritionValues values) => AiMacroValuesContext(
    calories: _round(values.calories),
    proteinG: _round(values.proteinG),
    carbohydrateG: _round(values.carbohydrateG),
    fatG: _round(values.fatG),
  );

  double _round(double value) => (value * 100).round() / 100;

  String _normalize(String value) => value
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ı', 'i')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u');
}
