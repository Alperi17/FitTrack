import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProgressRawData {
  const ProgressRawData({
    required this.targets,
    required this.weightMeasurements,
    required this.completedWorkouts,
    required this.workoutHistory,
    required this.personalRecords,
    required this.foodEntries,
  });

  final Map<String, dynamic>? targets;
  final List<Map<String, dynamic>> weightMeasurements;
  final List<Map<String, dynamic>> completedWorkouts;
  final List<Map<String, dynamic>> workoutHistory;
  final List<Map<String, dynamic>> personalRecords;
  final List<Map<String, dynamic>> foodEntries;
}

abstract interface class ProgressDataSource {
  Future<ProgressRawData> loadProgress({
    required DateTime rangeStart,
    required DateTime rangeEnd,
  });

  Future<void> addWeight(AddWeightInput input);

  Future<List<Map<String, dynamic>>> loadBodyMeasurements({
    required BodyMeasurementType type,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  });

  Future<void> addBodyMeasurement(AddBodyMeasurementInput input);
}

class ProgressService implements ProgressDataSource {
  const ProgressService(this._client);

  final SupabaseClient _client;

  @override
  Future<ProgressRawData> loadProgress({
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final user = _requireUser();
    final targets = await _client
        .from('user_targets')
        .select(
          'main_goal, training_level, target_weight_kg, '
          'daily_calorie_target, protein_target_g, '
          'carbohydrate_target_g, fat_target_g',
        )
        .eq('user_id', user.id)
        .maybeSingle();
    final weightMeasurements = await _client
        .from('body_measurements')
        .select('id, value, measured_at')
        .eq('user_id', user.id)
        .eq('measurement_type', 'weight')
        .eq('unit', 'kg')
        .order('measured_at');
    final completedWorkouts = await _client
        .from('workout_sessions')
        .select('id, started_at')
        .eq('user_id', user.id)
        .eq('status', 'completed');
    final rangeEndExclusive = rangeEnd.add(const Duration(days: 1));
    final workoutHistory = await _client
        .from('workout_sessions')
        .select('''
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
            workout_sets (
              id,
              set_number,
              weight_kg,
              reps,
              duration_seconds,
              distance_km,
              is_completed
            )
          )
        ''')
        .eq('user_id', user.id)
        .eq('status', 'completed')
        .gte('started_at', rangeStart.toUtc().toIso8601String())
        .lt('started_at', rangeEndExclusive.toUtc().toIso8601String())
        .order('started_at', ascending: false);
    final personalRecords = await _client
        .from('personal_records')
        .select('''
          id,
          record_type,
          value,
          unit,
          achieved_at,
          exercise:exercises (name)
        ''')
        .eq('user_id', user.id)
        .order('achieved_at', ascending: false);
    final foodEntries = await _client
        .from('food_entries')
        .select(
          'entry_date, calories_snapshot, protein_g_snapshot, '
          'carbohydrate_g_snapshot, fat_g_snapshot',
        )
        .eq('user_id', user.id)
        .gte('entry_date', _date(rangeStart))
        .lte('entry_date', _date(rangeEnd));

    return ProgressRawData(
      targets: targets,
      weightMeasurements: weightMeasurements,
      completedWorkouts: completedWorkouts,
      workoutHistory: workoutHistory,
      personalRecords: personalRecords,
      foodEntries: foodEntries,
    );
  }

  @override
  Future<void> addWeight(AddWeightInput input) async {
    final user = _requireUser();
    await _client.from('body_measurements').insert({
      'user_id': user.id,
      'measurement_type': 'weight',
      'value': input.valueKg,
      'unit': 'kg',
      'measured_at': input.measuredAt.toUtc().toIso8601String(),
    });
  }

  @override
  Future<List<Map<String, dynamic>>> loadBodyMeasurements({
    required BodyMeasurementType type,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    final user = _requireUser();
    final rangeEndExclusive = rangeEnd.add(const Duration(days: 1));
    return _client
        .from('body_measurements')
        .select('id, measurement_type, value, unit, measured_at')
        .eq('user_id', user.id)
        .eq('measurement_type', type.databaseValue)
        .eq('unit', 'cm')
        .gte('measured_at', rangeStart.toUtc().toIso8601String())
        .lt('measured_at', rangeEndExclusive.toUtc().toIso8601String())
        .order('measured_at');
  }

  @override
  Future<void> addBodyMeasurement(AddBodyMeasurementInput input) async {
    final user = _requireUser();
    await _client
        .from('body_measurements')
        .insert(bodyMeasurementInsertPayload(user.id, input));
  }

  User _requireUser() {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Oturum bulunamadı.');
    return user;
  }

  String _date(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}

Map<String, dynamic> bodyMeasurementInsertPayload(
  String userId,
  AddBodyMeasurementInput input,
) {
  return {
    'user_id': userId,
    'measurement_type': input.type.databaseValue,
    'value': input.valueCm,
    'unit': 'cm',
    'measured_at': input.measuredAt.toUtc().toIso8601String(),
  };
}
