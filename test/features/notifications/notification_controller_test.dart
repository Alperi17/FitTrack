import 'dart:async';

import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/auth/domain/models/auth_user.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:fittrack/features/notifications/data/services/local_notification_scheduler.dart';
import 'package:fittrack/features/notifications/domain/models/notification_preferences.dart';
import 'package:fittrack/features/notifications/domain/repositories/notification_repository.dart';
import 'package:fittrack/features/notifications/presentation/controllers/notification_controller.dart';
import 'package:fittrack/features/notifications/presentation/providers/notification_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('save permission, repository ve scheduler sırasını korur', () async {
    final events = <String>[];
    final repository = _FakeRepository(events: events);
    final scheduler = _FakeScheduler(events: events);
    final container = _container(repository, scheduler);
    addTearDown(container.dispose);
    await container.read(notificationControllerProvider.future);

    final saved = await container
        .read(notificationControllerProvider.notifier)
        .save(_preferences);

    expect(saved, isTrue);
    expect(events, ['permission', 'update', 'reconcile']);
    expect(repository.lastUpdate, same(_preferences));
  });

  test(
    'permission denied ise tercih kaydolur ve schedule temizlenir',
    () async {
      final events = <String>[];
      final repository = _FakeRepository(events: events);
      final scheduler = _FakeScheduler(
        events: events,
        permission: NotificationPermissionStatus.denied,
      );
      final container = _container(repository, scheduler);
      addTearDown(container.dispose);
      await container.read(notificationControllerProvider.future);

      final saved = await container
          .read(notificationControllerProvider.notifier)
          .save(_preferences);

      expect(saved, isTrue);
      expect(events, ['permission', 'request', 'update', 'cancel']);
      expect(scheduler.reconciles, 0);
    },
  );

  test('loading sırasında ikinci save engellenir', () async {
    final repository = _FakeRepository(delayUpdate: true);
    final scheduler = _FakeScheduler();
    final container = _container(repository, scheduler);
    addTearDown(container.dispose);
    await container.read(notificationControllerProvider.future);
    final controller = container.read(notificationControllerProvider.notifier);

    final first = controller.save(_preferences);
    await container.pump();
    final second = await controller.save(_preferences);

    expect(second, isFalse);
    expect(repository.updates, 1);
    repository.completeUpdate();
    expect(await first, isTrue);
  });

  test('repository hatası controller error stateine aktarılır', () async {
    final repository = _FakeRepository(failUpdate: true);
    final scheduler = _FakeScheduler();
    final container = _container(repository, scheduler);
    addTearDown(container.dispose);
    await container.read(notificationControllerProvider.future);

    expect(
      await container
          .read(notificationControllerProvider.notifier)
          .save(_preferences),
      isFalse,
    );
    expect(container.read(notificationControllerProvider).hasError, isTrue);
    expect(scheduler.reconciles, 0);
  });

  test('auth loading sırasında lifecycle scheduler çalıştırmaz', () async {
    final scheduler = _FakeScheduler();
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWithValue(const AsyncLoading()),
        localNotificationSchedulerProvider.overrideWithValue(scheduler),
        notificationRepositoryProvider.overrideWithValue(_FakeRepository()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(notificationLifecycleProvider.future);

    expect(scheduler.events, isEmpty);
  });

  test(
    'authenticated lifecycle eski planı temizleyip reconcile eder',
    () async {
      final scheduler = _FakeScheduler();
      final repository = _FakeRepository();
      final container = ProviderContainer(
        overrides: [
          authStateProvider.overrideWithValue(
            const AsyncData(AuthUser(id: 'user-1', email: 'alper@example.com')),
          ),
          localNotificationSchedulerProvider.overrideWithValue(scheduler),
          notificationRepositoryProvider.overrideWithValue(repository),
        ],
      );
      addTearDown(container.dispose);

      await container.read(notificationLifecycleProvider.future);

      expect(scheduler.events, ['permission', 'reconcile']);
      expect(repository.loads, 1);
    },
  );

  test('auth error lifecycle managed bildirimleri temizler', () async {
    final scheduler = _FakeScheduler();
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWithValue(
          AsyncError(StateError('auth failed'), StackTrace.current),
        ),
        localNotificationSchedulerProvider.overrideWithValue(scheduler),
        notificationRepositoryProvider.overrideWithValue(_FakeRepository()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(notificationLifecycleProvider.future);

    expect(scheduler.events, ['cancel']);
  });

  test('null auth lifecycle managed bildirimleri temizler', () async {
    final scheduler = _FakeScheduler();
    final container = ProviderContainer(
      overrides: [
        authStateProvider.overrideWithValue(const AsyncData<AuthUser?>(null)),
        localNotificationSchedulerProvider.overrideWithValue(scheduler),
        notificationRepositoryProvider.overrideWithValue(_FakeRepository()),
      ],
    );
    addTearDown(container.dispose);

    await container.read(notificationLifecycleProvider.future);

    expect(scheduler.events, ['cancel']);
  });
}

ProviderContainer _container(
  NotificationRepository repository,
  LocalNotificationScheduler scheduler,
) {
  return ProviderContainer(
    overrides: [
      notificationRepositoryProvider.overrideWithValue(repository),
      localNotificationSchedulerProvider.overrideWithValue(scheduler),
    ],
  );
}

const _preferences = NotificationPreferences(
  workoutReminderEnabled: true,
  workoutReminderTime: NotificationTime(hour: 18, minute: 0),
  mealReminderEnabled: false,
  mealReminderTime: NotificationTime(hour: 20, minute: 0),
  dailyCalorieReminderEnabled: true,
  dailyCalorieReminderTime: NotificationTime(hour: 21, minute: 0),
);

class _FakeRepository implements NotificationRepository {
  _FakeRepository({
    this.events,
    this.delayUpdate = false,
    this.failUpdate = false,
  });

  final List<String>? events;
  final bool delayUpdate;
  final bool failUpdate;
  var loads = 0;
  var updates = 0;
  NotificationPreferences? lastUpdate;
  Completer<Result<void>>? _completer;

  @override
  Future<Result<NotificationPreferences>> getPreferences() async {
    loads++;
    return const Success(_preferences);
  }

  @override
  Future<Result<void>> updatePreferences(NotificationPreferences preferences) {
    events?.add('update');
    updates++;
    lastUpdate = preferences;
    if (failUpdate) {
      return Future.value(const Failure(DatabaseException('update failed')));
    }
    if (!delayUpdate) return Future.value(const Success(null));
    _completer = Completer<Result<void>>();
    return _completer!.future;
  }

  void completeUpdate() => _completer?.complete(const Success(null));
}

class _FakeScheduler implements LocalNotificationScheduler {
  _FakeScheduler({
    List<String>? events,
    this.permission = NotificationPermissionStatus.granted,
  }) : events = events ?? [];

  final List<String> events;
  NotificationPermissionStatus permission;
  var reconciles = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationPermissionStatus> permissionStatus() async {
    events.add('permission');
    return permission;
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    events.add('request');
    return permission;
  }

  @override
  Future<void> openNotificationSettings() async {
    events.add('settings');
  }

  @override
  Future<void> reconcile(NotificationPreferences preferences) async {
    events.add('reconcile');
    reconciles++;
  }

  @override
  Future<void> cancelManagedNotifications() async {
    events.add('cancel');
  }
}
