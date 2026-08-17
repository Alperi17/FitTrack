import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:fittrack/features/notifications/data/repositories/supabase_notification_repository.dart';
import 'package:fittrack/features/notifications/data/services/local_notification_scheduler.dart';
import 'package:fittrack/features/notifications/data/services/notification_preferences_service.dart';
import 'package:fittrack/features/notifications/domain/models/notification_preferences.dart';
import 'package:fittrack/features/notifications/domain/repositories/notification_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final notificationPreferencesServiceProvider =
    Provider<NotificationPreferencesDataSource>((ref) {
      return NotificationPreferencesService(ref.watch(supabaseClientProvider));
    });

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return SupabaseNotificationRepository(
    ref.watch(notificationPreferencesServiceProvider),
  );
});

final notificationPlatformGatewayProvider =
    Provider<NotificationPlatformGateway>((ref) {
      return FlutterLocalNotificationGateway();
    });

final localNotificationSchedulerProvider = Provider<LocalNotificationScheduler>(
  (ref) {
    return DeviceLocalNotificationScheduler(
      ref.watch(notificationPlatformGatewayProvider),
    );
  },
);

final notificationPreferencesProvider = FutureProvider<NotificationPreferences>(
  (ref) async {
    final result = await ref
        .watch(notificationRepositoryProvider)
        .getPreferences();
    return switch (result) {
      Success<NotificationPreferences>(:final data) => data,
      Failure<NotificationPreferences>(:final error) => throw error,
    };
  },
);

final notificationPermissionProvider =
    FutureProvider<NotificationPermissionStatus>((ref) {
      return ref.watch(localNotificationSchedulerProvider).permissionStatus();
    });

final notificationLifecycleProvider = FutureProvider<void>((ref) async {
  final authState = ref.watch(authStateProvider);
  if (authState.isLoading) return;

  final scheduler = ref.watch(localNotificationSchedulerProvider);
  final repository = authState.hasError || authState.value == null
      ? null
      : ref.watch(notificationRepositoryProvider);
  if (repository == null) {
    await scheduler.cancelManagedNotifications();
    return;
  }

  final result = await repository.getPreferences();
  if (result case Success<NotificationPreferences>(:final data)) {
    final permission = await scheduler.permissionStatus();
    if (permission == NotificationPermissionStatus.granted) {
      await scheduler.reconcile(data);
    }
  }
});
