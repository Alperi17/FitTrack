enum Gender {
  male('male'),
  female('female'),
  preferNotToSay('prefer_not_to_say');

  const Gender(this.databaseValue);
  final String databaseValue;
}

enum MainGoal {
  weightLoss('weight_loss'),
  weightMaintenance('weight_maintenance'),
  muscleGain('muscle_gain'),
  strengthGain('strength_gain'),
  generalFitness('general_fitness');

  const MainGoal(this.databaseValue);
  final String databaseValue;
}

enum TrainingLevel {
  beginner('beginner'),
  intermediate('intermediate'),
  advanced('advanced');

  const TrainingLevel(this.databaseValue);
  final String databaseValue;
}

enum ActivityLevel {
  sedentary('sedentary', 1.2),
  lightlyActive('lightly_active', 1.375),
  moderatelyActive('moderately_active', 1.55),
  veryActive('very_active', 1.725),
  extraActive('extra_active', 1.9);

  const ActivityLevel(this.databaseValue, this.multiplier);
  final String databaseValue;
  final double multiplier;
}

class OnboardingInput {
  const OnboardingInput({
    required this.displayName,
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.currentWeightKg,
    required this.targetWeightKg,
    required this.mainGoal,
    required this.trainingLevel,
    required this.weeklyTrainingFrequency,
    required this.equipmentAccess,
    required this.activityLevel,
  });

  final String displayName;
  final Gender gender;
  final int age;
  final double heightCm;
  final double currentWeightKg;
  final double targetWeightKg;
  final MainGoal mainGoal;
  final TrainingLevel trainingLevel;
  final int weeklyTrainingFrequency;
  final Set<String> equipmentAccess;
  final ActivityLevel activityLevel;

  DateTime birthDateAt(DateTime now) {
    final day = now.day == 29 && now.month == 2 ? 28 : now.day;
    return DateTime(now.year - age, now.month, day);
  }
}
