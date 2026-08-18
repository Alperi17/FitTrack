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
      final workoutHistory = raw.workoutHistory
          .map(_workoutFromRow)
          .toList(growable: false);
      final personalRecords = raw.personalRecords
          .map(_personalRecordFromRow)
          .toList(growable: false);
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
        personalRecordCount: personalRecords.length,
        dailyCalorieTarget: _nullableNumber(
          raw.targets?['daily_calorie_target'],
        )?.round(),
        proteinTargetG: _nullableNumber(raw.targets?['protein_target_g']),
        carbohydrateTargetG: _nullableNumber(
          raw.targets?['carbohydrate_target_g'],
        ),
        fatTargetG: _nullableNumber(raw.targets?['fat_target_g']),
        averageCalories: averageCalories,
        nutritionLoggedDayCount: nutrition.length,
        weightHistory: visibleWeights,
        workoutHistory: workoutHistory,
        personalRecords: personalRecords,
        nutritionHistory: nutrition,
        mainGoal: raw.targets?['main_goal'] as String?,
        trainingLevel: raw.targets?['training_level'] as String?,
      );
    });
  }

  @override
  Future<Result<void>> addWeight(AddWeightInput input) {
    return guard(() => _service.addWeight(input));
  }

  @override
  Future<Result<BodyMeasurementSeries>> loadBodyMeasurements(
    BodyMeasurementType type,
    ProgressRange range,
  ) {
    return guard(() async {
      final now = _now();
      final rangeEnd = DateTime(now.year, now.month, now.day);
      final rangeStart = rangeEnd.subtract(Duration(days: range.days - 1));
      final rows = await _service.loadBodyMeasurements(
        type: type,
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
      );
      final measurements =
          rows
              .map((row) => _bodyMeasurementFromRow(row, type))
              .toList(growable: false)
            ..sort((a, b) => a.measuredAt.compareTo(b.measuredAt));
      return BodyMeasurementSeries(
        type: type,
        range: range,
        measurements: measurements,
      );
    });
  }

  @override
  Future<Result<void>> addBodyMeasurement(AddBodyMeasurementInput input) {
    return guard(() => _service.addBodyMeasurement(input));
  }

  WeightMeasurement _weightFromRow(Map<String, dynamic> row) {
    return WeightMeasurement(
      id: row['id'] as String,
      valueKg: _number(row['value']),
      measuredAt: DateTime.parse(row['measured_at'] as String).toLocal(),
    );
  }

  BodyMeasurement _bodyMeasurementFromRow(
    Map<String, dynamic> row,
    BodyMeasurementType expectedType,
  ) {
    final type = BodyMeasurementType.values
        .where((value) => value.databaseValue == row['measurement_type'])
        .firstOrNull;
    if (type == null || type != expectedType || row['unit'] != 'cm') {
      throw const FormatException('Geçersiz vücut ölçümü kaydı.');
    }
    return BodyMeasurement(
      id: row['id'] as String,
      type: type,
      valueCm: _number(row['value']),
      measuredAt: DateTime.parse(row['measured_at'] as String).toLocal(),
    );
  }

  WorkoutHistoryItem _workoutFromRow(Map<String, dynamic> row) {
    final exercises = (row['workout_session_exercises'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>()
        .map(_workoutExerciseFromRow)
        .toList(growable: false);
    exercises.sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return WorkoutHistoryItem(
      id: row['id'] as String,
      title: row['title'] as String,
      programName: row['program_name_snapshot'] as String?,
      dayName: row['day_name_snapshot'] as String?,
      status: row['status'] as String,
      startedAt: DateTime.parse(row['started_at'] as String).toLocal(),
      endedAt: switch (row['ended_at']) {
        final String value => DateTime.parse(value).toLocal(),
        _ => null,
      },
      exercises: exercises,
    );
  }

  WorkoutHistoryExercise _workoutExerciseFromRow(Map<String, dynamic> row) {
    final sets = (row['workout_sets'] as List<dynamic>? ?? [])
        .cast<Map<String, dynamic>>()
        .where((set) => set['is_completed'] == true)
        .map(
          (set) => WorkoutHistorySet(
            id: set['id'] as String,
            setNumber: _integer(set['set_number']),
            weightKg: _nullableNumber(set['weight_kg']),
            reps: _nullableInteger(set['reps']),
            durationSeconds: _nullableInteger(set['duration_seconds']),
            distanceKm: _nullableNumber(set['distance_km']),
          ),
        )
        .toList(growable: false);
    sets.sort((a, b) => a.setNumber.compareTo(b.setNumber));
    return WorkoutHistoryExercise(
      id: row['id'] as String,
      exerciseId: row['exercise_id'] as String?,
      name: row['exercise_name_snapshot'] as String,
      exerciseType: row['exercise_type_snapshot'] as String,
      sortOrder: _integer(row['sort_order']),
      sets: sets,
    );
  }

  PersonalRecordItem _personalRecordFromRow(Map<String, dynamic> row) {
    final exercise = row['exercise'] as Map<String, dynamic>?;
    return PersonalRecordItem(
      id: row['id'] as String,
      exerciseName: exercise?['name'] as String? ?? 'Bilinmeyen egzersiz',
      recordType: row['record_type'] as String,
      value: _number(row['value']),
      unit: row['unit'] as String,
      achievedAt: DateTime.parse(row['achieved_at'] as String).toLocal(),
    );
  }

  List<DailyNutritionTotal> _nutritionByDay(List<Map<String, dynamic>> rows) {
    final totals = <DateTime, _NutritionAccumulator>{};
    for (final row in rows) {
      final parsed = DateTime.parse(row['entry_date'] as String);
      final date = DateTime(parsed.year, parsed.month, parsed.day);
      final total = totals.putIfAbsent(date, _NutritionAccumulator.new);
      total.calories += _number(row['calories_snapshot']);
      total.proteinG += _number(row['protein_g_snapshot']);
      total.carbohydrateG += _number(row['carbohydrate_g_snapshot']);
      total.fatG += _number(row['fat_g_snapshot']);
    }
    final result = totals.entries
        .map(
          (entry) => DailyNutritionTotal(
            date: entry.key,
            calories: entry.value.calories,
            proteinG: entry.value.proteinG,
            carbohydrateG: entry.value.carbohydrateG,
            fatG: entry.value.fatG,
          ),
        )
        .toList(growable: false);
    result.sort((a, b) => a.date.compareTo(b.date));
    return result;
  }

  static double _number(Object? value) => (value as num?)?.toDouble() ?? 0;

  static double? _nullableNumber(Object? value) {
    return (value as num?)?.toDouble();
  }

  static int _integer(Object? value) => (value as num?)?.toInt() ?? 0;

  static int? _nullableInteger(Object? value) => (value as num?)?.toInt();
}

class _NutritionAccumulator {
  double calories = 0;
  double proteinG = 0;
  double carbohydrateG = 0;
  double fatG = 0;
}
