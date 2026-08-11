import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/workouts/data/repositories/supabase_workout_repository.dart';
import 'package:fittrack/features/workouts/data/services/workout_service.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'aktif session egzersiz ve setlerini sirali olarak geri yukler',
    () async {
      final repository = SupabaseWorkoutRepository(_FakeWorkoutDataSource());

      final result = await repository.loadActiveWorkout();

      expect(result, isA<Success<WorkoutSessionModel?>>());
      final session = (result as Success<WorkoutSessionModel?>).data!;
      expect(session.programName, 'Yağ Kaybı Başlangıç');
      expect(session.exercises.map((exercise) => exercise.sortOrder), [1, 2]);
      expect(session.exercises.first.sets.map((set) => set.setNumber), [1, 2]);
      expect(session.completedSetCount, 1);
      expect(session.totalSetCount, 3);
      expect(session.firstIncompleteExerciseIndex, 0);
    },
  );

  test('set girdisini servise aktarir ve bitis ozetini esler', () async {
    final service = _FakeWorkoutDataSource();
    final repository = SupabaseWorkoutRepository(service);
    const input = WorkoutSetInput(weightKg: 42.5, reps: 10);

    final setResult = await repository.completeSet('set-1', input);
    final summaryResult = await repository.completeWorkout('session-id');

    expect(setResult, isA<Success<void>>());
    expect(service.completedSetId, 'set-1');
    expect(service.completedSetInput, same(input));
    final summary = (summaryResult as Success<WorkoutSummary>).data;
    expect(summary.durationSeconds, 615);
    expect(summary.totalSets, 4);
    expect(summary.totalVolumeKg, 425);
    expect(summary.newPrCount, 3);
  });
}

class _FakeWorkoutDataSource implements WorkoutDataSource {
  String? completedSetId;
  WorkoutSetInput? completedSetInput;

  @override
  Future<void> cancelWorkout(String sessionId) async {}

  @override
  Future<Map<String, dynamic>> completeWorkout(String sessionId) async {
    return {
      'session_id': sessionId,
      'duration_seconds': 615,
      'total_sets': 4,
      'total_volume_kg': 425,
      'new_pr_count': 3,
    };
  }

  @override
  Future<void> completeSet(String setId, WorkoutSetInput input) async {
    completedSetId = setId;
    completedSetInput = input;
  }

  @override
  Future<Map<String, dynamic>?> loadActiveWorkout() async => _sessionRaw();

  @override
  Future<Map<String, dynamic>> loadWorkout(String sessionId) async {
    return _sessionRaw();
  }

  @override
  Future<String> startWorkout(String programDayId) async => 'session-id';
}

Map<String, dynamic> _sessionRaw() {
  return {
    'id': 'session-id',
    'title': 'Gün 1',
    'program_name_snapshot':
        'Ya\u00c4\u0178 Kayb\u00c4\u00b1 Ba\u00c5\u0178lang\u00c4\u00b1\u00c3\u00a7',
    'day_name_snapshot': 'Gün 1',
    'status': 'in_progress',
    'started_at': '2026-08-11T08:00:00.000Z',
    'ended_at': null,
    'workout_session_exercises': [
      {
        'id': 'exercise-relation-2',
        'exercise_id': 'exercise-2',
        'exercise_name_snapshot': 'Push Up',
        'exercise_type_snapshot': 'strength',
        'sort_order': 2,
        'rest_seconds': 60,
        'workout_sets': [
          {
            'id': 'set-3',
            'set_number': 1,
            'weight_kg': null,
            'reps': null,
            'duration_seconds': null,
            'distance_km': null,
            'is_completed': false,
            'completed_at': null,
          },
        ],
      },
      {
        'id': 'exercise-relation-1',
        'exercise_id': 'exercise-1',
        'exercise_name_snapshot': 'Goblet Squat',
        'exercise_type_snapshot': 'strength',
        'sort_order': 1,
        'rest_seconds': 90,
        'workout_sets': [
          {
            'id': 'set-2',
            'set_number': 2,
            'weight_kg': null,
            'reps': null,
            'duration_seconds': null,
            'distance_km': null,
            'is_completed': false,
            'completed_at': null,
          },
          {
            'id': 'set-1',
            'set_number': 1,
            'weight_kg': 42.5,
            'reps': 10,
            'duration_seconds': null,
            'distance_km': null,
            'is_completed': true,
            'completed_at': '2026-08-11T08:02:00.000Z',
          },
        ],
      },
    ],
  };
}
