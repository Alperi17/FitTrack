import 'package:fittrack/features/onboarding/domain/models/onboarding_input.dart';
import 'package:fittrack/features/onboarding/domain/services/nutrition_target_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Mifflin-St Jeor ile kilo verme hedeflerini hesaplar', () {
    const input = OnboardingInput(
      displayName: 'Alper',
      gender: Gender.male,
      age: 30,
      heightCm: 180,
      currentWeightKg: 80,
      targetWeightKg: 74,
      mainGoal: MainGoal.weightLoss,
      trainingLevel: TrainingLevel.intermediate,
      weeklyTrainingFrequency: 4,
      equipmentAccess: {'gym'},
      activityLevel: ActivityLevel.moderatelyActive,
    );

    final result = NutritionTargetCalculator.calculate(input);

    expect(result.bmr, 1780);
    expect(result.tdee, 2759);
    expect(result.dailyCalories, 2259);
    expect(result.proteinGrams, 144);
    expect(result.fatGrams, 64);
    expect(result.carbohydrateGrams, closeTo(276.75, 0.01));
    expect(result.waterTargetMl, 2800);
  });

  test('cok dusuk kalori hedefini guvenli alt sinirda tutar', () {
    const input = OnboardingInput(
      displayName: 'Test',
      gender: Gender.female,
      age: 75,
      heightCm: 145,
      currentWeightKg: 40,
      targetWeightKg: 35,
      mainGoal: MainGoal.weightLoss,
      trainingLevel: TrainingLevel.beginner,
      weeklyTrainingFrequency: 1,
      equipmentAccess: {'none'},
      activityLevel: ActivityLevel.sedentary,
    );

    final result = NutritionTargetCalculator.calculate(input);

    expect(result.dailyCalories, 1200);
    expect(result.carbohydrateGrams, greaterThanOrEqualTo(0));
    expect(result.waterTargetMl, 1500);
  });
}
