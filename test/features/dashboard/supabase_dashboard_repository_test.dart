import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/data/repositories/supabase_dashboard_repository.dart';
import 'package:fittrack/features/dashboard/data/services/dashboard_service.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('food entry snapshotlarini dashboard toplamlarina yansitir', () async {
    final repository = SupabaseDashboardRepository(_FakeDashboardService());

    final result = await repository.loadDashboard();

    expect(result, isA<Success<DashboardSummary>>());
    final summary = (result as Success<DashboardSummary>).data;
    expect(summary.consumedCalories, 500);
    expect(summary.consumedProtein, 32);
    expect(summary.consumedCarbohydrate, 58);
    expect(summary.consumedFat, 16);
    expect(summary.todayWorkoutProgramDayId, 'day-1');
    expect(summary.todayWorkoutTitle, 'Bacak günü');
  });

  test('dinlenme gununde program day alanlarini null map eder', () async {
    final repository = SupabaseDashboardRepository(
      _FakeDashboardService(todayProgramDay: null),
    );

    final result = await repository.loadDashboard();
    final summary = (result as Success<DashboardSummary>).data;

    expect(summary.todayWorkoutProgramDayId, isNull);
    expect(summary.todayWorkoutTitle, isNull);
  });
}

class _FakeDashboardService implements DashboardService {
  _FakeDashboardService({
    this.todayProgramDay = const {'id': 'day-1', 'title': 'Bacak günü'},
  });

  final Map<String, dynamic>? todayProgramDay;

  @override
  Future<DashboardRawData> loadDashboard() async {
    return DashboardRawData(
      profile: const {'display_name': 'QA'},
      targets: const {
        'daily_calorie_target': 2200,
        'protein_target_g': 150,
        'carbohydrate_target_g': 230,
        'fat_target_g': 70,
        'water_target_ml': 2500,
        'target_weight_kg': 75,
      },
      foodEntries: const [
        {
          'calories_snapshot': 190,
          'protein_g_snapshot': 6.5,
          'carbohydrate_g_snapshot': 34,
          'fat_g_snapshot': 3.5,
        },
        {
          'calories_snapshot': 310,
          'protein_g_snapshot': 25.5,
          'carbohydrate_g_snapshot': 24,
          'fat_g_snapshot': 12.5,
        },
      ],
      waterEntries: const [],
      todayProgramDay: todayProgramDay,
      todayExerciseCount: 0,
      latestWeight: null,
      completedWorkoutsThisWeek: 0,
    );
  }

  @override
  Future<void> addWater(int amountMl) async {}
}
