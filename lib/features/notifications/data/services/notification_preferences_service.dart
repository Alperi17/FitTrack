import 'package:fittrack/features/notifications/domain/models/notification_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract interface class NotificationPreferencesDataSource {
  Future<Map<String, dynamic>> getPreferences();

  Future<void> updatePreferences(NotificationPreferences preferences);
}

class NotificationPreferencesService
    implements NotificationPreferencesDataSource {
  const NotificationPreferencesService(this._client);

  final SupabaseClient _client;

  @override
  Future<Map<String, dynamic>> getPreferences() async {
    final user = _requireUser();
    final row = await _client
        .from('notification_preferences')
        .select(
          'workout_reminder_enabled, workout_reminder_time, '
          'meal_reminder_enabled, meal_reminder_time, '
          'daily_calorie_reminder_enabled, daily_calorie_reminder_time',
        )
        .eq('user_id', user.id)
        .maybeSingle();
    if (row == null) {
      throw StateError('Bildirim tercihleri bulunamadı.');
    }
    return row;
  }

  @override
  Future<void> updatePreferences(NotificationPreferences preferences) async {
    final user = _requireUser();
    await _client
        .from('notification_preferences')
        .update({
          'workout_reminder_enabled': preferences.workoutReminderEnabled,
          'workout_reminder_time': preferences.workoutReminderTime
              .toDatabaseValue(),
          'meal_reminder_enabled': preferences.mealReminderEnabled,
          'meal_reminder_time': preferences.mealReminderTime.toDatabaseValue(),
          'daily_calorie_reminder_enabled':
              preferences.dailyCalorieReminderEnabled,
          'daily_calorie_reminder_time': preferences.dailyCalorieReminderTime
              .toDatabaseValue(),
        })
        .eq('user_id', user.id)
        .select('user_id')
        .single();
  }

  User _requireUser() {
    final user = _client.auth.currentUser;
    if (user == null) throw const AuthException('Oturum bulunamadı.');
    return user;
  }
}
