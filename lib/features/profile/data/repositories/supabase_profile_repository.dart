import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/profile/data/services/profile_service.dart';
import 'package:fittrack/features/profile/domain/models/profile_models.dart';
import 'package:fittrack/features/profile/domain/repositories/profile_repository.dart';

class SupabaseProfileRepository extends RepositoryBase
    implements ProfileRepository {
  const SupabaseProfileRepository(this._service);

  final ProfileDataSource _service;

  @override
  Future<Result<ProfileSnapshot>> getProfileSnapshot() {
    return guard(() async {
      final raw = await _service.getProfileSnapshot();
      return ProfileSnapshot(
        email: raw.email,
        displayName: raw.profile?['display_name'] as String?,
        gender: raw.profile?['gender'] as String?,
        birthDate: _date(raw.profile?['birth_date']),
        heightCm: _number(raw.profile?['height_cm']),
        currentWeightKg: _number(raw.latestWeight?['value']),
        targetWeightKg: _number(raw.targets?['target_weight_kg']),
        mainGoal: raw.targets?['main_goal'] as String?,
        trainingLevel: raw.targets?['training_level'] as String?,
        weeklyTrainingFrequency: _integer(
          raw.targets?['weekly_training_frequency'],
        ),
        dailyActivityLevel: raw.targets?['daily_activity_level'] as String?,
        dailyCalorieTarget: _integer(raw.targets?['daily_calorie_target']),
        proteinTargetG: _number(raw.targets?['protein_target_g']),
        carbohydrateTargetG: _number(raw.targets?['carbohydrate_target_g']),
        fatTargetG: _number(raw.targets?['fat_target_g']),
        waterTargetMl: _integer(raw.targets?['water_target_ml']) ?? 2500,
        calorieTargetIsManual:
            raw.targets?['calorie_target_is_manual'] as bool? ?? false,
        macroTargetsAreManual:
            raw.targets?['macro_targets_are_manual'] as bool? ?? false,
      );
    });
  }

  @override
  Future<Result<void>> updateBasicProfile(BasicProfileUpdate input) {
    final validation = _validateBasic(input);
    return validation ?? guard(() => _service.updateBasicProfile(input));
  }

  @override
  Future<Result<void>> addWeightMeasurement(WeightMeasurementInput input) {
    if (input.valueKg < 20 || input.valueKg > 500) {
      return Future.value(_validationFailure('Kilo 20–500 kg olmalıdır.'));
    }
    return guard(() => _service.addWeightMeasurement(input));
  }

  @override
  Future<Result<void>> updateTargets(ProfileTargetsUpdate input) {
    final validation = _validateTargets(input);
    return validation ?? guard(() => _service.updateTargets(input));
  }

  Future<Result<void>>? _validateBasic(BasicProfileUpdate input) {
    if (input.displayName.trim().length < 2) {
      return Future.value(_validationFailure('Ad en az 2 karakter olmalıdır.'));
    }
    if (!const {'male', 'female', 'prefer_not_to_say'}.contains(input.gender)) {
      return Future.value(_validationFailure('Geçersiz cinsiyet değeri.'));
    }
    if (input.heightCm < 50 || input.heightCm > 260) {
      return Future.value(_validationFailure('Boy 50–260 cm olmalıdır.'));
    }
    return null;
  }

  Future<Result<void>>? _validateTargets(ProfileTargetsUpdate input) {
    if (input.targetWeightKg < 20 ||
        input.targetWeightKg > 500 ||
        input.weeklyTrainingFrequency < 1 ||
        input.weeklyTrainingFrequency > 7 ||
        input.dailyCalorieTarget < 500 ||
        input.dailyCalorieTarget > 15000 ||
        input.proteinTargetG < 0 ||
        input.carbohydrateTargetG < 0 ||
        input.fatTargetG < 0 ||
        input.waterTargetMl < 250 ||
        input.waterTargetMl > 20000) {
      return Future.value(_validationFailure('Hedef değerleri geçersiz.'));
    }
    if (!const {
          'weight_loss',
          'weight_maintenance',
          'muscle_gain',
          'strength_gain',
          'general_fitness',
        }.contains(input.mainGoal) ||
        !const {
          'beginner',
          'intermediate',
          'advanced',
        }.contains(input.trainingLevel) ||
        !const {
          'sedentary',
          'lightly_active',
          'moderately_active',
          'very_active',
          'extra_active',
        }.contains(input.dailyActivityLevel)) {
      return Future.value(_validationFailure('Hedef seçimi geçersiz.'));
    }
    return null;
  }

  Failure<void> _validationFailure(String message) =>
      Failure(DatabaseException(message, code: 'validation_error'));

  static double? _number(Object? value) => (value as num?)?.toDouble();
  static int? _integer(Object? value) => (value as num?)?.toInt();
  static DateTime? _date(Object? value) => switch (value) {
    final String date => DateTime.tryParse(date),
    _ => null,
  };
}
