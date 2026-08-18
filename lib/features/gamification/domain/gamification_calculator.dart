import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';

class GamificationCalculator {
  const GamificationCalculator();

  static const xpPerWorkout = 100;
  static const xpPerLevel = 500;
  static const hydrationTargetMl = 2000;
  static const bodyMeasurementWhitelist = {
    'waist',
    'chest',
    'arm',
    'hip',
    'leg',
  };

  GamificationLevel levelForXp(int totalXp) {
    if (totalXp < 0) throw ArgumentError.value(totalXp, 'totalXp');
    return GamificationLevel(
      level: (totalXp ~/ xpPerLevel) + 1,
      currentLevelXp: totalXp % xpPerLevel,
      nextLevelXp: xpPerLevel,
    );
  }

  GamificationSummary calculate({
    required int completedWorkoutCount,
    required Iterable<DateTime> completedWorkoutDates,
    required Iterable<DateTime> foodEntryDates,
    required Iterable<WaterEntrySnapshot> waterEntries,
    required Iterable<String> bodyMeasurementTypes,
    required DateTime now,
  }) {
    if (completedWorkoutCount < 0) {
      throw ArgumentError.value(completedWorkoutCount, 'completedWorkoutCount');
    }
    final totalXp = completedWorkoutCount * xpPerWorkout;
    final level = levelForXp(totalXp);
    final streak = weeklyStreak(completedWorkoutDates, now: now);
    final nutritionDays = foodEntryDates.map(_dateOnly).toSet().length;
    final hydratedDays = _hydratedDayCount(waterEntries);
    final bodyTypes = bodyMeasurementTypes
        .where(bodyMeasurementWhitelist.contains)
        .toSet()
        .length;

    return GamificationSummary(
      totalXp: totalXp,
      level: level.level,
      currentLevelXp: level.currentLevelXp,
      nextLevelXp: level.nextLevelXp,
      weeklyStreak: streak,
      achievements: [
        Achievement(
          type: AchievementType.firstStep,
          isUnlocked: completedWorkoutCount >= 1,
        ),
        Achievement(type: AchievementType.consistency, isUnlocked: streak >= 4),
        Achievement(
          type: AchievementType.nutritionTracker,
          isUnlocked: nutritionDays >= 7,
        ),
        Achievement(
          type: AchievementType.hydrationRoutine,
          isUnlocked: hydratedDays >= 7,
        ),
        Achievement(
          type: AchievementType.bodyAnalyst,
          isUnlocked: bodyTypes >= 3,
        ),
      ],
    );
  }

  int weeklyStreak(Iterable<DateTime> workoutDates, {required DateTime now}) {
    final activeWeeks = workoutDates.map(_weekStart).toSet();
    final currentWeek = _weekStart(now);
    var cursor = activeWeeks.contains(currentWeek)
        ? currentWeek
        : currentWeek.subtract(const Duration(days: 7));
    if (!activeWeeks.contains(cursor)) return 0;

    var streak = 0;
    while (activeWeeks.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 7));
    }
    return streak;
  }

  int _hydratedDayCount(Iterable<WaterEntrySnapshot> entries) {
    final totals = <DateTime, int>{};
    for (final entry in entries) {
      final date = _dateOnly(entry.date);
      totals.update(
        date,
        (amount) => amount + entry.amountMl,
        ifAbsent: () => entry.amountMl,
      );
    }
    return totals.values.where((amount) => amount >= hydrationTargetMl).length;
  }

  DateTime _weekStart(DateTime value) {
    final date = _dateOnly(value);
    return date.subtract(Duration(days: date.weekday - DateTime.monday));
  }

  DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
