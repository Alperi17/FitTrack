enum ProgressRange {
  sevenDays(7),
  thirtyDays(30);

  const ProgressRange(this.days);

  final int days;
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
  const DailyNutritionTotal({required this.date, required this.calories});

  final DateTime date;
  final double calories;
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
    required this.averageCalories,
    required this.nutritionLoggedDayCount,
    required this.weightHistory,
    required this.nutritionHistory,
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
  final double? averageCalories;
  final int nutritionLoggedDayCount;
  final List<WeightMeasurement> weightHistory;
  final List<DailyNutritionTotal> nutritionHistory;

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
