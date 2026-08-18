import 'package:supabase_flutter/supabase_flutter.dart';

class GamificationRawData {
  const GamificationRawData({
    required this.completedWorkoutCount,
    required this.completedWorkouts,
    required this.foodEntries,
    required this.waterEntries,
    required this.bodyMeasurements,
  });

  final int completedWorkoutCount;
  final List<Map<String, dynamic>> completedWorkouts;
  final List<Map<String, dynamic>> foodEntries;
  final List<Map<String, dynamic>> waterEntries;
  final List<Map<String, dynamic>> bodyMeasurements;
}

abstract interface class GamificationDataSource {
  Future<GamificationRawData> loadGamification();
}

class GamificationService implements GamificationDataSource {
  const GamificationService(this._client);

  static const _pageSize = 500;
  final SupabaseClient _client;

  @override
  Future<GamificationRawData> loadGamification() async {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Oturum bulunamadı.');

    final values = await Future.wait<Object>([
      _client
          .from('workout_sessions')
          .count()
          .eq('user_id', user.id)
          .eq('status', 'completed'),
      _loadCompletedWorkouts(user.id),
      _loadFoodEntries(user.id),
      _loadWaterEntries(user.id),
      _loadBodyMeasurements(user.id),
    ]);
    return GamificationRawData(
      completedWorkoutCount: values[0] as int,
      completedWorkouts: values[1] as List<Map<String, dynamic>>,
      foodEntries: values[2] as List<Map<String, dynamic>>,
      waterEntries: values[3] as List<Map<String, dynamic>>,
      bodyMeasurements: values[4] as List<Map<String, dynamic>>,
    );
  }

  Future<List<Map<String, dynamic>>> _loadCompletedWorkouts(String userId) =>
      _loadPages((from, to) {
        return _client
            .from('workout_sessions')
            .select('started_at, ended_at')
            .eq('user_id', userId)
            .eq('status', 'completed')
            .order('started_at', ascending: false)
            .range(from, to);
      });

  Future<List<Map<String, dynamic>>> _loadFoodEntries(String userId) =>
      _loadPages((from, to) {
        return _client
            .from('food_entries')
            .select('entry_date')
            .eq('user_id', userId)
            .order('entry_date', ascending: false)
            .range(from, to);
      });

  Future<List<Map<String, dynamic>>> _loadWaterEntries(String userId) =>
      _loadPages((from, to) {
        return _client
            .from('water_entries')
            .select('entry_date, amount_ml')
            .eq('user_id', userId)
            .order('entry_date', ascending: false)
            .range(from, to);
      });

  Future<List<Map<String, dynamic>>> _loadBodyMeasurements(String userId) =>
      _loadPages((from, to) {
        return _client
            .from('body_measurements')
            .select('measurement_type')
            .eq('user_id', userId)
            .eq('unit', 'cm')
            .inFilter('measurement_type', const [
              'waist',
              'chest',
              'arm',
              'hip',
              'leg',
            ])
            .range(from, to);
      });

  Future<List<Map<String, dynamic>>> _loadPages(
    Future<List<Map<String, dynamic>>> Function(int from, int to) loadPage,
  ) async {
    final rows = <Map<String, dynamic>>[];
    for (var from = 0; ; from += _pageSize) {
      final page = await loadPage(from, from + _pageSize - 1);
      rows.addAll(page);
      if (page.length < _pageSize) break;
    }
    return rows;
  }
}
