import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/notifications/data/services/local_notification_scheduler.dart';
import 'package:fittrack/features/notifications/domain/models/notification_preferences.dart';
import 'package:fittrack/features/notifications/presentation/providers/notification_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> save(NotificationPreferences preferences) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final scheduler = ref.read(localNotificationSchedulerProvider);

    try {
      var permission = await scheduler.permissionStatus();
      if (_hasEnabledReminder(preferences) &&
          permission == NotificationPermissionStatus.denied) {
        permission = await scheduler.requestPermission();
      }

      final result = await ref
          .read(notificationRepositoryProvider)
          .updatePreferences(preferences);
      if (result case Failure<void>(:final error)) {
        state = AsyncError(error, StackTrace.current);
        return false;
      }

      if (permission == NotificationPermissionStatus.granted) {
        await scheduler.reconcile(preferences);
      } else {
        await scheduler.cancelManagedNotifications();
      }

      state = const AsyncData(null);
      ref.invalidate(notificationPreferencesProvider);
      ref.invalidate(notificationPermissionProvider);
      return true;
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      ref.invalidate(notificationPreferencesProvider);
      ref.invalidate(notificationPermissionProvider);
      return false;
    }
  }

  Future<void> openNotificationSettings() async {
    await ref
        .read(localNotificationSchedulerProvider)
        .openNotificationSettings();
    ref.invalidate(notificationPermissionProvider);
  }

  bool _hasEnabledReminder(NotificationPreferences preferences) =>
      preferences.workoutReminderEnabled ||
      preferences.mealReminderEnabled ||
      preferences.dailyCalorieReminderEnabled;
}

final notificationControllerProvider =
    AsyncNotifierProvider<NotificationController, void>(
      NotificationController.new,
    );
