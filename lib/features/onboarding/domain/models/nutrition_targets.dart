class NutritionTargets {
  const NutritionTargets({
    required this.bmr,
    required this.tdee,
    required this.dailyCalories,
    required this.proteinGrams,
    required this.carbohydrateGrams,
    required this.fatGrams,
    required this.waterTargetMl,
  });

  final double bmr;
  final double tdee;
  final int dailyCalories;
  final double proteinGrams;
  final double carbohydrateGrams;
  final double fatGrams;
  final int waterTargetMl;
}
