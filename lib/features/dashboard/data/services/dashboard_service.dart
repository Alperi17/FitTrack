import 'package:supabase_flutter/supabase_flutter.dart';

class DashboardRawData {
  const DashboardRawData({
    required this.profile,
    required this.targets,
    required this.foodEntries,
    required this.waterEntries,
    required this.todayProgramDay,
    required this.todayExerciseCount,
    required this.latestWeight,
    required this.completedWorkoutsThisWeek,
  });

  final Map<String, dynamic>? profile;
  final Map<String, dynamic>? targets;
  final List<Map<String, dynamic>> foodEntries;
  final List<Map<String, dynamic>> waterEntries;
  final Map<String, dynamic>? todayProgramDay;
  final int todayExerciseCount;
  final Map<String, dynamic>? latestWeight;
  final int completedWorkoutsThisWeek;
}

class DashboardService {
  const DashboardService(this._client);

  final SupabaseClient _client;

  Future<DashboardRawData> loadDashboard() async {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Oturum bulunamadı.');

    final now = DateTime.now();
    final date = _date(now);
    final weekStart = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - DateTime.monday));

    final profile = await _client
        .from('profiles')
        .select('display_name')
        .eq('user_id', user.id)
        .maybeSingle();
    final targets = await _client
        .from('user_targets')
        .select(
          'daily_calorie_target, protein_target_g, carbohydrate_target_g, '
          'fat_target_g, water_target_ml, target_weight_kg',
        )
        .eq('user_id', user.id)
        .maybeSingle();
    final foodEntries = await _client
        .from('food_entries')
        .select(
          'calories_snapshot, protein_g_snapshot, '
          'carbohydrate_g_snapshot, fat_g_snapshot',
        )
        .eq('user_id', user.id)
        .eq('entry_date', date);
    final waterEntries = await _client
        .from('water_entries')
        .select('amount_ml')
        .eq('user_id', user.id)
        .eq('entry_date', date);
    final activeProgram = await _client
        .from('user_programs')
        .select('id')
        .eq('user_id', user.id)
        .eq('is_active', true)
        .order('created_at')
        .limit(1)
        .maybeSingle();

    Map<String, dynamic>? todayProgramDay;
    var todayExerciseCount = 0;
    if (activeProgram != null) {
      todayProgramDay = await _client
          .from('user_program_days')
          .select('id, title')
          .eq('user_program_id', activeProgram['id'] as String)
          .eq('scheduled_weekday', now.weekday)
          .limit(1)
          .maybeSingle();
      if (todayProgramDay != null) {
        final exercises = await _client
            .from('user_program_exercises')
            .select('id')
            .eq('user_program_day_id', todayProgramDay['id'] as String);
        todayExerciseCount = exercises.length;
      }
    }

    final latestWeight = await _client
        .from('body_measurements')
        .select('value')
        .eq('user_id', user.id)
        .eq('measurement_type', 'weight')
        .order('measured_at', ascending: false)
        .limit(1)
        .maybeSingle();
    final weeklyWorkouts = await _client
        .from('workout_sessions')
        .select('id')
        .eq('user_id', user.id)
        .eq('status', 'completed')
        .gte('started_at', weekStart.toUtc().toIso8601String());

    return DashboardRawData(
      profile: profile,
      targets: targets,
      foodEntries: foodEntries,
      waterEntries: waterEntries,
      todayProgramDay: todayProgramDay,
      todayExerciseCount: todayExerciseCount,
      latestWeight: latestWeight,
      completedWorkoutsThisWeek: weeklyWorkouts.length,
    );
  }

  Future<void> addWater(int amountMl) async {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Oturum bulunamadı.');
    await _client.from('water_entries').insert({
      'user_id': user.id,
      'entry_date': _date(DateTime.now()),
      'amount_ml': amountMl,
    });
  }

  String _date(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}
