enum ProgressRange {
  sevenDays(7),
  thirtyDays(30);

  const ProgressRange(this.days);

  final int days;
}

enum BodyMeasurementType { waist, chest, arm, hip, leg }

const bodyMeasurementTypeLabels = <BodyMeasurementType, String>{
  BodyMeasurementType.waist: 'Bel',
  BodyMeasurementType.chest: 'Göğüs',
  BodyMeasurementType.arm: 'Kol',
  BodyMeasurementType.hip: 'Kalça',
  BodyMeasurementType.leg: 'Bacak',
};

const bodyMeasurementTypeValues = <BodyMeasurementType, String>{
  BodyMeasurementType.waist: 'waist',
  BodyMeasurementType.chest: 'chest',
  BodyMeasurementType.arm: 'arm',
  BodyMeasurementType.hip: 'hip',
  BodyMeasurementType.leg: 'leg',
};

extension BodyMeasurementTypeLabel on BodyMeasurementType {
  String get label => bodyMeasurementTypeLabels[this]!;
  String get databaseValue => bodyMeasurementTypeValues[this]!;
}

class BodyMeasurement {
  const BodyMeasurement({
    required this.id,
    required this.type,
    required this.valueCm,
    required this.measuredAt,
  });

  final String id;
  final BodyMeasurementType type;
  final double valueCm;
  final DateTime measuredAt;
}

class BodyMeasurementSeries {
  const BodyMeasurementSeries({
    required this.type,
    required this.range,
    required this.measurements,
  });

  final BodyMeasurementType type;
  final ProgressRange range;
  final List<BodyMeasurement> measurements;

  BodyMeasurement? get latest => measurements.lastOrNull;

  double? get changeCm => measurements.length < 2
      ? null
      : measurements.last.valueCm - measurements.first.valueCm;
}

class AddBodyMeasurementInput {
  const AddBodyMeasurementInput({
    required this.type,
    required this.valueCm,
    required this.measuredAt,
  });

  final BodyMeasurementType type;
  final double valueCm;
  final DateTime measuredAt;
}

class WeightMeasurement {
  const WeightMeasurement({
    required this.id,
    required this.valueKg,
    required this.measuredAt,
  });

  final String id;
  final double valueKg;
  final DateTime measuredAt;
}

class DailyNutritionTotal {
  const DailyNutritionTotal({
    required this.date,
    required this.calories,
    required this.proteinG,
    required this.carbohydrateG,
    required this.fatG,
  });

  final DateTime date;
  final double calories;
  final double proteinG;
  final double carbohydrateG;
  final double fatG;
}

class WorkoutHistorySet {
  const WorkoutHistorySet({
    required this.id,
    required this.setNumber,
    this.weightKg,
    this.reps,
    this.durationSeconds,
    this.distanceKm,
  });

  final String id;
  final int setNumber;
  final double? weightKg;
  final int? reps;
  final int? durationSeconds;
  final double? distanceKm;

  double get volumeKg => (weightKg ?? 0) * (reps ?? 0);
}

class WorkoutHistoryExercise {
  const WorkoutHistoryExercise({
    required this.id,
    this.exerciseId,
    required this.name,
    required this.exerciseType,
    required this.sortOrder,
    required this.sets,
  });

  final String id;
  final String? exerciseId;
  final String name;
  final String exerciseType;
  final int sortOrder;
  final List<WorkoutHistorySet> sets;

  double get totalVolumeKg =>
      sets.fold(0, (total, set) => total + set.volumeKg);
}

class WorkoutHistoryItem {
  const WorkoutHistoryItem({
    required this.id,
    required this.title,
    required this.programName,
    required this.dayName,
    required this.status,
    required this.startedAt,
    required this.endedAt,
    required this.exercises,
  });

  final String id;
  final String title;
  final String? programName;
  final String? dayName;
  final String status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final List<WorkoutHistoryExercise> exercises;

  int get durationSeconds {
    final end = endedAt;
    if (end == null) return 0;
    final seconds = end.difference(startedAt).inSeconds;
    return seconds < 0 ? 0 : seconds;
  }

  int get totalSetCount =>
      exercises.fold(0, (total, exercise) => total + exercise.sets.length);

  double get totalVolumeKg =>
      exercises.fold(0, (total, exercise) => total + exercise.totalVolumeKg);
}

class PersonalRecordItem {
  const PersonalRecordItem({
    required this.id,
    required this.exerciseName,
    required this.recordType,
    required this.value,
    required this.unit,
    required this.achievedAt,
  });

  final String id;
  final String exerciseName;
  final String recordType;
  final double value;
  final String unit;
  final DateTime achievedAt;
}

class ProgressSummary {
  const ProgressSummary({
    required this.range,
    required this.currentWeightKg,
    required this.targetWeightKg,
    required this.weightChangeKg,
    required this.remainingWeightKg,
    required this.completedWorkoutsThisWeek,
    required this.totalCompletedWorkouts,
    required this.personalRecordCount,
    required this.dailyCalorieTarget,
    required this.proteinTargetG,
    required this.carbohydrateTargetG,
    required this.fatTargetG,
    required this.averageCalories,
    required this.nutritionLoggedDayCount,
    required this.weightHistory,
    required this.workoutHistory,
    required this.personalRecords,
    required this.nutritionHistory,
    this.mainGoal,
    this.trainingLevel,
  });

  final ProgressRange range;
  final double? currentWeightKg;
  final double? targetWeightKg;
  final double? weightChangeKg;
  final double? remainingWeightKg;
  final int completedWorkoutsThisWeek;
  final int totalCompletedWorkouts;
  final int personalRecordCount;
  final int? dailyCalorieTarget;
  final double? proteinTargetG;
  final double? carbohydrateTargetG;
  final double? fatTargetG;
  final double? averageCalories;
  final int nutritionLoggedDayCount;
  final List<WeightMeasurement> weightHistory;
  final List<WorkoutHistoryItem> workoutHistory;
  final List<PersonalRecordItem> personalRecords;
  final List<DailyNutritionTotal> nutritionHistory;
  final String? mainGoal;
  final String? trainingLevel;

  bool get isEmpty =>
      currentWeightKg == null &&
      targetWeightKg == null &&
      totalCompletedWorkouts == 0 &&
      personalRecordCount == 0 &&
      dailyCalorieTarget == null &&
      nutritionLoggedDayCount == 0;
}

class AddWeightInput {
  const AddWeightInput({required this.valueKg, required this.measuredAt});

  final double valueKg;
  final DateTime measuredAt;
}
