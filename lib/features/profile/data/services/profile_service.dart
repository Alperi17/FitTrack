import 'package:fittrack/features/profile/domain/models/profile_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProfileRawData {
  const ProfileRawData({
    required this.email,
    required this.profile,
    required this.targets,
    required this.latestWeight,
  });

  final String? email;
  final Map<String, dynamic>? profile;
  final Map<String, dynamic>? targets;
  final Map<String, dynamic>? latestWeight;
}

abstract interface class ProfileDataSource {
  Future<ProfileRawData> getProfileSnapshot();

  Future<void> updateBasicProfile(BasicProfileUpdate input);

  Future<void> addWeightMeasurement(WeightMeasurementInput input);

  Future<void> updateTargets(ProfileTargetsUpdate input);
}

class ProfileService implements ProfileDataSource {
  const ProfileService(this._client);

  final SupabaseClient _client;

  @override
  Future<ProfileRawData> getProfileSnapshot() async {
    final user = _requireUser();
    final profile = await _client
        .from('profiles')
        .select('display_name, gender, birth_date, height_cm')
        .eq('user_id', user.id)
        .maybeSingle();
    final targets = await _client
        .from('user_targets')
        .select(
          'target_weight_kg, main_goal, training_level, '
          'weekly_training_frequency, daily_activity_level, '
          'daily_calorie_target, protein_target_g, carbohydrate_target_g, '
          'fat_target_g, water_target_ml, calorie_target_is_manual, '
          'macro_targets_are_manual',
        )
        .eq('user_id', user.id)
        .maybeSingle();
    final latestWeight = await _client
        .from('body_measurements')
        .select('value, measured_at')
        .eq('user_id', user.id)
        .eq('measurement_type', 'weight')
        .eq('unit', 'kg')
        .order('measured_at', ascending: false)
        .limit(1)
        .maybeSingle();
    return ProfileRawData(
      email: user.email,
      profile: profile,
      targets: targets,
      latestWeight: latestWeight,
    );
  }

  @override
  Future<void> updateBasicProfile(BasicProfileUpdate input) async {
    final user = _requireUser();
    await _client
        .from('profiles')
        .update({
          'display_name': input.displayName.trim(),
          'gender': input.gender,
          'birth_date': _date(input.birthDate),
          'height_cm': input.heightCm,
        })
        .eq('user_id', user.id)
        .select('user_id')
        .single();
  }

  @override
  Future<void> addWeightMeasurement(WeightMeasurementInput input) async {
    final user = _requireUser();
    await _client.from('body_measurements').insert({
      'user_id': user.id,
      'measurement_type': 'weight',
      'value': input.valueKg,
      'unit': 'kg',
      'measured_at': input.measuredAt.toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> updateTargets(ProfileTargetsUpdate input) async {
    final user = _requireUser();
    await _client
        .from('user_targets')
        .update({
          'target_weight_kg': input.targetWeightKg,
          'main_goal': input.mainGoal,
          'training_level': input.trainingLevel,
          'weekly_training_frequency': input.weeklyTrainingFrequency,
          'daily_activity_level': input.dailyActivityLevel,
          'daily_calorie_target': input.dailyCalorieTarget,
          'protein_target_g': input.proteinTargetG,
          'carbohydrate_target_g': input.carbohydrateTargetG,
          'fat_target_g': input.fatTargetG,
          'water_target_ml': input.waterTargetMl,
          'calorie_target_is_manual': input.calorieTargetIsManual,
          'macro_targets_are_manual': input.macroTargetsAreManual,
        })
        .eq('user_id', user.id)
        .select('user_id')
        .single();
  }

  User _requireUser() {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Oturum bulunamadı.');
    return user;
  }

  String _date(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-'
      '${value.month.toString().padLeft(2, '0')}-'
      '${value.day.toString().padLeft(2, '0')}';
}
