import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/gamification/data/repositories/supabase_gamification_repository.dart';
import 'package:fittrack/features/gamification/data/services/gamification_service.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'Supabase satirlarini mapler ve ended_at degerini tercih eder',
    () async {
      final repository = SupabaseGamificationRepository(
        _DataSource(
          const GamificationRawData(
            completedWorkoutCount: 2,
            completedWorkouts: [
              {
                'started_at': '2026-08-03T09:00:00.000Z',
                'ended_at': '2026-08-10T10:00:00.000Z',
              },
              {'started_at': '2026-08-17T09:00:00.000Z', 'ended_at': null},
            ],
            foodEntries: [
              {'entry_date': '2026-08-01'},
              {'entry_date': '2026-08-01'},
            ],
            waterEntries: [
              {'entry_date': '2026-08-01', 'amount_ml': 2000},
            ],
            bodyMeasurements: [
              {'measurement_type': 'waist'},
              {'measurement_type': 'chest'},
              {'measurement_type': 'arm'},
            ],
          ),
        ),
        now: () => DateTime(2026, 8, 19),
      );

      final result = await repository.loadGamification();
      expect(result, isA<Success<GamificationSummary>>());
      final data = (result as Success<GamificationSummary>).data;
      expect(data.totalXp, 200);
      expect(data.weeklyStreak, 2);
      expect(data.unlockedAchievementCount, 2);
    },
  );

  test('data source ve mapping hatalarini Failure olarak doner', () async {
    final sourceFailure = SupabaseGamificationRepository(
      _DataSource.error(StateError('load failed')),
    );
    expect(await sourceFailure.loadGamification(), isA<Failure>());

    final mappingFailure = SupabaseGamificationRepository(
      _DataSource(
        const GamificationRawData(
          completedWorkoutCount: 1,
          completedWorkouts: [
            {'started_at': null, 'ended_at': null},
          ],
          foodEntries: [],
          waterEntries: [],
          bodyMeasurements: [],
        ),
      ),
    );
    expect(await mappingFailure.loadGamification(), isA<Failure>());
  });
}

class _DataSource implements GamificationDataSource {
  _DataSource(this.data) : error = null;
  _DataSource.error(this.error) : data = null;

  final GamificationRawData? data;
  final Object? error;

  @override
  Future<GamificationRawData> loadGamification() async {
    if (error != null) throw error!;
    return data!;
  }
}
