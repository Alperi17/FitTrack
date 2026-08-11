class NutritionTargets {
  const NutritionTargets({
    required this.calories,
    required this.proteinG,
    required this.carbohydrateG,
    required this.fatG,
  });

  final int calories;
  final double proteinG;
  final double carbohydrateG;
  final double fatG;
}

class MealType {
  const MealType({
    required this.id,
    required this.name,
    required this.sortOrder,
  });

  final String id;
  final String name;
  final int sortOrder;
}

class FoodItem {
  const FoodItem({
    required this.id,
    required this.name,
    required this.source,
    required this.servingQuantity,
    required this.servingUnit,
    required this.calories,
    required this.proteinG,
    required this.carbohydrateG,
    required this.fatG,
    required this.isFavorite,
    this.brand,
  });

  final String id;
  final String name;
  final String? brand;
  final String source;
  final double servingQuantity;
  final String servingUnit;
  final double calories;
  final double proteinG;
  final double carbohydrateG;
  final double fatG;
  final bool isFavorite;

  NutritionValues valuesFor(double quantity) {
    final multiplier = quantity / servingQuantity;
    return NutritionValues(
      calories: calories * multiplier,
      proteinG: proteinG * multiplier,
      carbohydrateG: carbohydrateG * multiplier,
      fatG: fatG * multiplier,
    );
  }
}

class NutritionValues {
  const NutritionValues({
    required this.calories,
    required this.proteinG,
    required this.carbohydrateG,
    required this.fatG,
  });

  final double calories;
  final double proteinG;
  final double carbohydrateG;
  final double fatG;
}

class FoodEntry {
  const FoodEntry({
    required this.id,
    required this.mealTypeId,
    required this.foodId,
    required this.foodName,
    required this.quantity,
    required this.unit,
    required this.values,
    required this.loggedAt,
  });

  final String id;
  final String mealTypeId;
  final String? foodId;
  final String foodName;
  final double quantity;
  final String unit;
  final NutritionValues values;
  final DateTime loggedAt;

  NutritionValues valuesFor(double newQuantity) {
    final multiplier = newQuantity / quantity;
    return NutritionValues(
      calories: values.calories * multiplier,
      proteinG: values.proteinG * multiplier,
      carbohydrateG: values.carbohydrateG * multiplier,
      fatG: values.fatG * multiplier,
    );
  }
}

class NutritionMeal {
  const NutritionMeal({required this.type, required this.entries});

  final MealType type;
  final List<FoodEntry> entries;

  NutritionValues get totals =>
      _sumValues(entries.map((entry) => entry.values));
}

class NutritionDay {
  const NutritionDay({
    required this.date,
    required this.targets,
    required this.meals,
  });

  final DateTime date;
  final NutritionTargets targets;
  final List<NutritionMeal> meals;

  NutritionValues get totals => _sumValues(
    meals.expand((meal) => meal.entries).map((entry) => entry.values),
  );
}

class FoodCatalog {
  const FoodCatalog({required this.foods});

  final List<FoodItem> foods;
}

class AddFoodEntryInput {
  const AddFoodEntryInput({
    required this.date,
    required this.mealTypeId,
    required this.food,
    required this.quantity,
  });

  final DateTime date;
  final String mealTypeId;
  final FoodItem food;
  final double quantity;
}

class NutritionEntryDraft {
  const NutritionEntryDraft({
    required this.date,
    required this.mealTypeId,
    required this.foodId,
    required this.foodName,
    required this.quantity,
    required this.unit,
    required this.values,
  });

  final DateTime date;
  final String mealTypeId;
  final String? foodId;
  final String foodName;
  final double quantity;
  final String unit;
  final NutritionValues values;
}

class UpdateFoodEntryInput {
  const UpdateFoodEntryInput({required this.entry, required this.quantity});

  final FoodEntry entry;
  final double quantity;
}

class RepeatFoodEntryInput {
  const RepeatFoodEntryInput({
    required this.date,
    required this.mealTypeId,
    required this.entry,
  });

  final DateTime date;
  final String mealTypeId;
  final FoodEntry entry;
}

class NutritionEntryUpdate {
  const NutritionEntryUpdate({required this.quantity, required this.values});

  final double quantity;
  final NutritionValues values;
}

class CustomFoodInput {
  const CustomFoodInput({
    required this.name,
    required this.servingQuantity,
    required this.servingUnit,
    required this.calories,
    required this.proteinG,
    required this.carbohydrateG,
    required this.fatG,
  });

  final String name;
  final double servingQuantity;
  final String servingUnit;
  final double calories;
  final double proteinG;
  final double carbohydrateG;
  final double fatG;
}

NutritionValues _sumValues(Iterable<NutritionValues> values) {
  var calories = 0.0;
  var protein = 0.0;
  var carbohydrate = 0.0;
  var fat = 0.0;
  for (final value in values) {
    calories += value.calories;
    protein += value.proteinG;
    carbohydrate += value.carbohydrateG;
    fat += value.fatG;
  }
  return NutritionValues(
    calories: calories,
    proteinG: protein,
    carbohydrateG: carbohydrate,
    fatG: fat,
  );
}
