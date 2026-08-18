import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/data/services/dashboard_service.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/domain/repositories/dashboard_repository.dart';

class SupabaseDashboardRepository extends RepositoryBase
    implements DashboardRepository {
  const SupabaseDashboardRepository(this._service);

  final DashboardService _service;

  @override
  Future<Result<DashboardSummary>> loadDashboard() {
    return guard(() async {
      final raw = await _service.loadDashboard();
      final food = raw.foodEntries;

      return DashboardSummary(
        displayName: raw.profile?['display_name'] as String? ?? 'Sporcu',
        calorieTarget: _integer(raw.targets?['daily_calorie_target']),
        consumedCalories: _sum(food, 'calories_snapshot'),
        proteinTarget: _number(raw.targets?['protein_target_g']),
        consumedProtein: _sum(food, 'protein_g_snapshot'),
        carbohydrateTarget: _number(raw.targets?['carbohydrate_target_g']),
        consumedCarbohydrate: _sum(food, 'carbohydrate_g_snapshot'),
        fatTarget: _number(raw.targets?['fat_target_g']),
        consumedFat: _sum(food, 'fat_g_snapshot'),
        waterTargetMl: _integer(raw.targets?['water_target_ml']),
        consumedWaterMl: raw.waterEntries.fold(
          0,
          (total, entry) => total + _integer(entry['amount_ml']),
        ),
        todayWorkoutProgramDayId: raw.todayProgramDay?['id'] as String?,
        todayWorkoutTitle: raw.todayProgramDay?['title'] as String?,
        todayWorkoutExerciseCount: raw.todayExerciseCount,
        currentWeightKg: _nullableNumber(raw.latestWeight?['value']),
        targetWeightKg: _nullableNumber(raw.targets?['target_weight_kg']),
        completedWorkoutsThisWeek: raw.completedWorkoutsThisWeek,
      );
    });
  }

  @override
  Future<Result<void>> addWater(int amountMl) =>
      guard(() => _service.addWater(amountMl));

  static double _sum(List<Map<String, dynamic>> rows, String key) {
    return rows.fold(0, (total, row) => total + _number(row[key]));
  }

  static double _number(Object? value) => (value as num?)?.toDouble() ?? 0;

  static double? _nullableNumber(Object? value) {
    return (value as num?)?.toDouble();
  }

  static int _integer(Object? value) => (value as num?)?.round() ?? 0;
}
