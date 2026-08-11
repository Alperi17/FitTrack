import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/progress/data/services/progress_service.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/domain/repositories/progress_repository.dart';

class SupabaseProgressRepository extends RepositoryBase
    implements ProgressRepository {
  SupabaseProgressRepository(this._service, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final ProgressDataSource _service;
  final DateTime Function() _now;

  @override
  Future<Result<ProgressSummary>> loadProgress(ProgressRange range) {
    return guard(() async {
      final now = _now();
      final rangeEnd = DateTime(now.year, now.month, now.day);
      final rangeStart = rangeEnd.subtract(Duration(days: range.days - 1));
      final raw = await _service.loadProgress(
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
      );
      final allWeights =
          raw.weightMeasurements.map(_weightFromRow).toList(growable: false)
            ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
      final rangeEndExclusive = rangeEnd.add(const Duration(days: 1));
      final visibleWeights = allWeights
          .where(
            (item) =>
                !item.measuredAt.isBefore(rangeStart) &&
                item.measuredAt.isBefore(rangeEndExclusive),
          )
          .toList(growable: false);
      final currentWeight = allWeights.lastOrNull?.valueKg;
      final firstWeight = allWeights.firstOrNull?.valueKg;
      final targetWeight = _nullableNumber(raw.targets?['target_weight_kg']);
      final nutrition = _nutritionByDay(raw.foodEntries);
      final averageCalories = nutrition.isEmpty
          ? null
          : nutrition.fold<double>(0, (sum, day) => sum + day.calories) /
                nutrition.length;
      final weekStart = rangeEnd.subtract(
        Duration(days: now.weekday - DateTime.monday),
      );

      return ProgressSummary(
        range: range,
        currentWeightKg: currentWeight,
        targetWeightKg: targetWeight,
        weightChangeKg: currentWeight == null || firstWeight == null
            ? null
            : currentWeight - firstWeight,
        remainingWeightKg: currentWeight == null || targetWeight == null
            ? null
            : (currentWeight - targetWeight).abs(),
        completedWorkoutsThisWeek: raw.completedWorkouts.where((row) {
          final startedAt = DateTime.parse(
            row['started_at'] as String,
          ).toLocal();
          return !startedAt.isBefore(weekStart) &&
              startedAt.isBefore(rangeEndExclusive);
        }).length,
        totalCompletedWorkouts: raw.completedWorkouts.length,
        personalRecordCount: raw.personalRecords.length,
        dailyCalorieTarget: _nullableNumber(
          raw.targets?['daily_calorie_target'],
        )?.round(),
        averageCalories: averageCalories,
        nutritionLoggedDayCount: nutrition.length,
        weightHistory: visibleWeights,
        nutritionHistory: nutrition,
      );
    });
  }

  @override
  Future<Result<void>> addWeight(AddWeightInput input) {
    return guard(() => _service.addWeight(input));
  }

  WeightMeasurement _weightFromRow(Map<String, dynamic> row) {
    return WeightMeasurement(
      id: row['id'] as String,
      valueKg: _number(row['value']),
      measuredAt: DateTime.parse(row['measured_at'] as String).toLocal(),
    );
  }

  List<DailyNutritionTotal> _nutritionByDay(List<Map<String, dynamic>> rows) {
    final totals = <DateTime, double>{};
    for (final row in rows) {
      final parsed = DateTime.parse(row['entry_date'] as String);
      final date = DateTime(parsed.year, parsed.month, parsed.day);
      totals.update(
        date,
        (value) => value + _number(row['calories_snapshot']),
        ifAbsent: () => _number(row['calories_snapshot']),
      );
    }
    final result = totals.entries
        .map(
          (entry) =>
              DailyNutritionTotal(date: entry.key, calories: entry.value),
        )
        .toList(growable: false);
    result.sort((a, b) => a.date.compareTo(b.date));
    return result;
  }

  static double _number(Object? value) => (value as num?)?.toDouble() ?? 0;

  static double? _nullableNumber(Object? value) {
    return (value as num?)?.toDouble();
  }
}
