class ProfileSnapshot {
  const ProfileSnapshot({
    required this.email,
    required this.displayName,
    required this.gender,
    required this.birthDate,
    required this.heightCm,
    required this.currentWeightKg,
    required this.targetWeightKg,
    required this.mainGoal,
    required this.trainingLevel,
    required this.weeklyTrainingFrequency,
    required this.dailyActivityLevel,
    required this.dailyCalorieTarget,
    required this.proteinTargetG,
    required this.carbohydrateTargetG,
    required this.fatTargetG,
    required this.waterTargetMl,
    required this.calorieTargetIsManual,
    required this.macroTargetsAreManual,
  });

  final String? email;
  final String? displayName;
  final String? gender;
  final DateTime? birthDate;
  final double? heightCm;
  final double? currentWeightKg;
  final double? targetWeightKg;
  final String? mainGoal;
  final String? trainingLevel;
  final int? weeklyTrainingFrequency;
  final String? dailyActivityLevel;
  final int? dailyCalorieTarget;
  final double? proteinTargetG;
  final double? carbohydrateTargetG;
  final double? fatTargetG;
  final int waterTargetMl;
  final bool calorieTargetIsManual;
  final bool macroTargetsAreManual;
}

class BasicProfileUpdate {
  const BasicProfileUpdate({
    required this.displayName,
    required this.gender,
    required this.birthDate,
    required this.heightCm,
  });

  final String displayName;
  final String gender;
  final DateTime birthDate;
  final double heightCm;
}

class WeightMeasurementInput {
  const WeightMeasurementInput({
    required this.valueKg,
    required this.measuredAt,
  });

  final double valueKg;
  final DateTime measuredAt;
}

class ProfileTargetsUpdate {
  const ProfileTargetsUpdate({
    required this.targetWeightKg,
    required this.mainGoal,
    required this.trainingLevel,
    required this.weeklyTrainingFrequency,
    required this.dailyActivityLevel,
    required this.dailyCalorieTarget,
    required this.proteinTargetG,
    required this.carbohydrateTargetG,
    required this.fatTargetG,
    required this.waterTargetMl,
    required this.calorieTargetIsManual,
    required this.macroTargetsAreManual,
  });

  final double targetWeightKg;
  final String mainGoal;
  final String trainingLevel;
  final int weeklyTrainingFrequency;
  final String dailyActivityLevel;
  final int dailyCalorieTarget;
  final double proteinTargetG;
  final double carbohydrateTargetG;
  final double fatTargetG;
  final int waterTargetMl;
  final bool calorieTargetIsManual;
  final bool macroTargetsAreManual;
}
