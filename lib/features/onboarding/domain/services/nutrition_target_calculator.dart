import 'dart:math' as math;

import 'package:fittrack/features/onboarding/domain/models/nutrition_targets.dart';
import 'package:fittrack/features/onboarding/domain/models/onboarding_input.dart';

abstract final class NutritionTargetCalculator {
  static NutritionTargets calculate(OnboardingInput input) {
    final genderConstant = switch (input.gender) {
      Gender.male => 5.0,
      Gender.female => -161.0,
      Gender.preferNotToSay => -78.0,
    };
    final bmr =
        (10 * input.currentWeightKg) +
        (6.25 * input.heightCm) -
        (5 * input.age) +
        genderConstant;
    final tdee = bmr * input.activityLevel.multiplier;
    final calorieAdjustment = switch (input.mainGoal) {
      MainGoal.weightLoss => -500,
      MainGoal.muscleGain => 300,
      MainGoal.strengthGain => 200,
      MainGoal.weightMaintenance || MainGoal.generalFitness => 0,
    };
    final dailyCalories = (tdee + calorieAdjustment).round().clamp(1200, 6000);
    final proteinMultiplier = switch (input.mainGoal) {
      MainGoal.muscleGain ||
      MainGoal.strengthGain ||
      MainGoal.weightLoss => 1.8,
      MainGoal.weightMaintenance || MainGoal.generalFitness => 1.6,
    };
    final protein = input.currentWeightKg * proteinMultiplier;
    final fat = input.currentWeightKg * 0.8;
    final carbohydrate = math
        .max(0, (dailyCalories - (protein * 4) - (fat * 9)) / 4)
        .toDouble();
    final water = ((input.currentWeightKg * 35) / 50).round() * 50;

    return NutritionTargets(
      bmr: bmr,
      tdee: tdee,
      dailyCalories: dailyCalories,
      proteinGrams: protein,
      carbohydrateGrams: carbohydrate,
      fatGrams: fat,
      waterTargetMl: water.clamp(1500, 6000),
    );
  }
}
