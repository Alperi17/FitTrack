import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/notifications/data/services/notification_preferences_service.dart';
import 'package:fittrack/features/notifications/domain/models/notification_preferences.dart';
import 'package:fittrack/features/notifications/domain/repositories/notification_repository.dart';

class SupabaseNotificationRepository extends RepositoryBase
    implements NotificationRepository {
  const SupabaseNotificationRepository(this._service);

  final NotificationPreferencesDataSource _service;

  @override
  Future<Result<NotificationPreferences>> getPreferences() {
    return guard(() async {
      final row = await _service.getPreferences();
      return NotificationPreferences(
        workoutReminderEnabled: row['workout_reminder_enabled'] as bool,
        workoutReminderTime: NotificationTime.parse(
          row['workout_reminder_time'] as String,
        ),
        mealReminderEnabled: row['meal_reminder_enabled'] as bool,
        mealReminderTime: NotificationTime.parse(
          row['meal_reminder_time'] as String,
        ),
        dailyCalorieReminderEnabled:
            row['daily_calorie_reminder_enabled'] as bool,
        dailyCalorieReminderTime: NotificationTime.parse(
          row['daily_calorie_reminder_time'] as String,
        ),
      );
    });
  }

  @override
  Future<Result<void>> updatePreferences(NotificationPreferences preferences) {
    return guard(() => _service.updatePreferences(preferences));
  }
}
