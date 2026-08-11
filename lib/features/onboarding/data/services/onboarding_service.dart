import 'package:fittrack/core/supabase/supabase_service.dart';
import 'package:fittrack/features/onboarding/domain/models/nutrition_targets.dart';
import 'package:fittrack/features/onboarding/domain/models/onboarding_input.dart';

class OnboardingService extends SupabaseService {
  const OnboardingService(super.client);

  Future<bool> isCompleted() async {
    final response = await client
        .from('profiles')
        .select('onboarding_completed_at')
        .maybeSingle();
    return response?['onboarding_completed_at'] != null;
  }

  Future<void> complete({
    required OnboardingInput input,
    required NutritionTargets targets,
    required DateTime now,
  }) async {
    await client.rpc(
      'complete_onboarding',
      params: {
        'p_display_name': input.displayName.trim(),
        'p_gender': input.gender.databaseValue,
        'p_birth_date': _date(input.birthDateAt(now)),
        'p_height_cm': input.heightCm,
        'p_current_weight_kg': input.currentWeightKg,
        'p_target_weight_kg': input.targetWeightKg,
        'p_main_goal': input.mainGoal.databaseValue,
        'p_training_level': input.trainingLevel.databaseValue,
        'p_weekly_training_frequency': input.weeklyTrainingFrequency,
        'p_equipment_access': input.equipmentAccess.toList()..sort(),
        'p_daily_activity_level': input.activityLevel.databaseValue,
        'p_bmr_estimate': targets.bmr,
        'p_tdee_estimate': targets.tdee,
        'p_daily_calorie_target': targets.dailyCalories,
        'p_protein_target_g': targets.proteinGrams,
        'p_carbohydrate_target_g': targets.carbohydrateGrams,
        'p_fat_target_g': targets.fatGrams,
        'p_water_target_ml': targets.waterTargetMl,
      },
    );
  }

  String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
