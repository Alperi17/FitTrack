import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/notifications/data/repositories/supabase_notification_repository.dart';
import 'package:fittrack/features/notifications/data/services/notification_preferences_service.dart';
import 'package:fittrack/features/notifications/domain/models/notification_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationTime', () {
    test('Supabase time değerini parse eder ve saniyeli serialize eder', () {
      final time = NotificationTime.parse('18:05:00');

      expect(time, const NotificationTime(hour: 18, minute: 5));
      expect(time.toDatabaseValue(), '18:05:00');
      expect(time.format(), '18:05');
    });

    test('saniyesiz time değerini parse eder', () {
      expect(
        NotificationTime.parse('07:30'),
        const NotificationTime(hour: 7, minute: 30),
      );
    });

    test('geçersiz time değerini reddeder', () {
      expect(() => NotificationTime.parse('25:00:00'), throwsFormatException);
    });
  });

  group('SupabaseNotificationRepository', () {
    test('preferences satırını domain modeline map eder', () async {
      final repository = SupabaseNotificationRepository(
        _FakeNotificationService(),
      );

      final result = await repository.getPreferences();

      expect(result, isA<Success<NotificationPreferences>>());
      final preferences = (result as Success<NotificationPreferences>).data;
      expect(preferences.workoutReminderEnabled, isTrue);
      expect(
        preferences.workoutReminderTime,
        const NotificationTime(hour: 18, minute: 0),
      );
      expect(
        preferences.dailyCalorieReminderTime,
        const NotificationTime(hour: 21, minute: 15),
      );
    });

    test('service hatasını failure olarak aktarır', () async {
      final repository = SupabaseNotificationRepository(
        _FakeNotificationService(shouldFail: true),
      );

      expect(
        await repository.getPreferences(),
        isA<Failure<NotificationPreferences>>(),
      );
    });

    test('tek preferences payloadını service katmanına aktarır', () async {
      final service = _FakeNotificationService();
      final repository = SupabaseNotificationRepository(service);

      final result = await repository.updatePreferences(_preferences);

      expect(result, isA<Success<void>>());
      expect(service.updates, 1);
      expect(service.lastUpdate, same(_preferences));
    });
  });
}

const _preferences = NotificationPreferences(
  workoutReminderEnabled: true,
  workoutReminderTime: NotificationTime(hour: 18, minute: 0),
  mealReminderEnabled: false,
  mealReminderTime: NotificationTime(hour: 20, minute: 0),
  dailyCalorieReminderEnabled: true,
  dailyCalorieReminderTime: NotificationTime(hour: 21, minute: 15),
);

class _FakeNotificationService implements NotificationPreferencesDataSource {
  _FakeNotificationService({this.shouldFail = false});

  final bool shouldFail;
  var updates = 0;
  NotificationPreferences? lastUpdate;

  @override
  Future<Map<String, dynamic>> getPreferences() async {
    if (shouldFail) throw StateError('load failed');
    return {
      'workout_reminder_enabled': true,
      'workout_reminder_time': '18:00:00',
      'meal_reminder_enabled': false,
      'meal_reminder_time': '20:00:00',
      'daily_calorie_reminder_enabled': true,
      'daily_calorie_reminder_time': '21:15:00',
    };
  }

  @override
  Future<void> updatePreferences(NotificationPreferences preferences) async {
    if (shouldFail) throw StateError('update failed');
    updates++;
    lastUpdate = preferences;
  }
}
