import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class WorkoutDataSource {
  Future<Map<String, dynamic>?> loadActiveWorkout();

  Future<Map<String, dynamic>> loadWorkout(String sessionId);

  Future<String> startWorkout(String programDayId);

  Future<void> completeSet(String setId, WorkoutSetInput input);

  Future<void> cancelWorkout(String sessionId);

  Future<Map<String, dynamic>> completeWorkout(String sessionId);
}

class WorkoutService implements WorkoutDataSource {
  const WorkoutService(this._client);

  final SupabaseClient _client;

  static const _selection = '''
    id,
    title,
    program_name_snapshot,
    day_name_snapshot,
    status,
    started_at,
    ended_at,
    workout_session_exercises (
      id,
      exercise_id,
      exercise_name_snapshot,
      exercise_type_snapshot,
      sort_order,
      rest_seconds,
      workout_sets (
        id,
        set_number,
        weight_kg,
        reps,
        duration_seconds,
        distance_km,
        is_completed,
        completed_at
      )
    )
  ''';

  @override
  Future<Map<String, dynamic>?> loadActiveWorkout() async {
    final user = _requireUser();
    return _client
        .from('workout_sessions')
        .select(_selection)
        .eq('user_id', user.id)
        .eq('status', 'in_progress')
        .order('started_at', ascending: false)
        .limit(1)
        .maybeSingle();
  }

  @override
  Future<Map<String, dynamic>> loadWorkout(String sessionId) async {
    final user = _requireUser();
    return _client
        .from('workout_sessions')
        .select(_selection)
        .eq('id', sessionId)
        .eq('user_id', user.id)
        .single();
  }

  @override
  Future<String> startWorkout(String programDayId) async {
    _requireUser();
    return _client.rpc<String>(
      'start_workout_session',
      params: {'p_user_program_day_id': programDayId},
    );
  }

  @override
  Future<void> completeSet(String setId, WorkoutSetInput input) async {
    _requireUser();
    await _client
        .from('workout_sets')
        .update({
          'weight_kg': input.weightKg,
          'reps': input.reps,
          'duration_seconds': input.durationSeconds,
          'distance_km': input.distanceKm,
          'is_completed': true,
          'completed_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', setId)
        .select('id')
        .single();
  }

  @override
  Future<void> cancelWorkout(String sessionId) async {
    _requireUser();
    await _client.rpc<String>(
      'cancel_workout_session',
      params: {'p_workout_session_id': sessionId},
    );
  }

  @override
  Future<Map<String, dynamic>> completeWorkout(String sessionId) async {
    _requireUser();
    final response = await _client.rpc<Map<String, dynamic>>(
      'complete_workout_session',
      params: {'p_workout_session_id': sessionId},
    );
    return response;
  }

  User _requireUser() {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Oturum bulunamadi.');
    return user;
  }
}
