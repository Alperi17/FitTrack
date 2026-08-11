import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ProgressRawData {
  const ProgressRawData({
    required this.targets,
    required this.weightMeasurements,
    required this.completedWorkouts,
    required this.personalRecords,
    required this.foodEntries,
  });

  final Map<String, dynamic>? targets;
  final List<Map<String, dynamic>> weightMeasurements;
  final List<Map<String, dynamic>> completedWorkouts;
  final List<Map<String, dynamic>> personalRecords;
  final List<Map<String, dynamic>> foodEntries;
}

abstract interface class ProgressDataSource {
  Future<ProgressRawData> loadProgress({
    required DateTime rangeStart,
    required DateTime rangeEnd,
  });

  Future<void> addWeight(AddWeightInput input);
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
        .select('target_weight_kg, daily_calorie_target')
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
    final personalRecords = await _client
        .from('personal_records')
        .select('id')
        .eq('user_id', user.id);
    final foodEntries = await _client
        .from('food_entries')
        .select('entry_date, calories_snapshot')
        .eq('user_id', user.id)
        .gte('entry_date', _date(rangeStart))
        .lte('entry_date', _date(rangeEnd));

    return ProgressRawData(
      targets: targets,
      weightMeasurements: weightMeasurements,
      completedWorkouts: completedWorkouts,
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
