class DashboardSummary {
  const DashboardSummary({
    required this.displayName,
    required this.calorieTarget,
    required this.consumedCalories,
    required this.proteinTarget,
    required this.consumedProtein,
    required this.carbohydrateTarget,
    required this.consumedCarbohydrate,
    required this.fatTarget,
    required this.consumedFat,
    required this.waterTargetMl,
    required this.consumedWaterMl,
    required this.todayWorkoutProgramDayId,
    required this.todayWorkoutTitle,
    required this.todayWorkoutExerciseCount,
    required this.currentWeightKg,
    required this.targetWeightKg,
    required this.completedWorkoutsThisWeek,
  });

  final String displayName;
  final int calorieTarget;
  final double consumedCalories;
  final double proteinTarget;
  final double consumedProtein;
  final double carbohydrateTarget;
  final double consumedCarbohydrate;
  final double fatTarget;
  final double consumedFat;
  final int waterTargetMl;
  final int consumedWaterMl;
  final String? todayWorkoutProgramDayId;
  final String? todayWorkoutTitle;
  final int todayWorkoutExerciseCount;
  final double? currentWeightKg;
  final double? targetWeightKg;
  final int completedWorkoutsThisWeek;
}
