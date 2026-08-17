import 'package:fittrack/features/notifications/data/services/local_notification_scheduler.dart';
import 'package:fittrack/features/notifications/domain/models/notification_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('managed notification ID değerleri sabittir', () {
    expect(DeviceLocalNotificationScheduler.workoutNotificationId, 8301);
    expect(DeviceLocalNotificationScheduler.mealNotificationId, 8302);
    expect(DeviceLocalNotificationScheduler.calorieNotificationId, 8303);
  });

  test(
    'reconcile önce tüm managed IDleri iptal eder sonra enabled olanı kurar',
    () async {
      final gateway = _FakeGateway();
      final scheduler = DeviceLocalNotificationScheduler(gateway);

      await scheduler.reconcile(_preferences);

      expect(gateway.events, [
        'initialize',
        'cancel:8301',
        'cancel:8302',
        'cancel:8303',
        'schedule:8301:18:00',
        'schedule:8303:21:00',
      ]);
      expect(gateway.scheduledIds, [8301, 8303]);
    },
  );

  test(
    'tekrar reconcile duplicate yerine cancel ve reschedule yapar',
    () async {
      final gateway = _FakeGateway();
      final scheduler = DeviceLocalNotificationScheduler(gateway);

      await scheduler.reconcile(_preferences);
      await scheduler.reconcile(
        _preferences.copyWith(
          workoutReminderTime: const NotificationTime(hour: 19, minute: 30),
        ),
      );

      expect(gateway.initializeCalls, 1);
      expect(gateway.cancelledIds.where((id) => id == 8301), hasLength(2));
      expect(gateway.scheduledIds.where((id) => id == 8301), hasLength(2));
      expect(gateway.lastTimeFor(8301), '19:30');
    },
  );

  test(
    'toggle kapatılınca ID iptal edilir ve tekrar schedule edilmez',
    () async {
      final gateway = _FakeGateway();
      final scheduler = DeviceLocalNotificationScheduler(gateway);

      await scheduler.reconcile(
        _preferences.copyWith(
          workoutReminderEnabled: false,
          dailyCalorieReminderEnabled: false,
        ),
      );

      expect(gateway.cancelledIds, [8301, 8302, 8303]);
      expect(gateway.scheduledIds, isEmpty);
    },
  );

  test(
    'cancelManagedNotifications yalnız üç yönetilen IDyi temizler',
    () async {
      final gateway = _FakeGateway();
      final scheduler = DeviceLocalNotificationScheduler(gateway);

      await scheduler.cancelManagedNotifications();

      expect(gateway.cancelledIds, [8301, 8302, 8303]);
    },
  );

  test('permission sonuçlarını domain durumuna çevirir', () async {
    final gateway = _FakeGateway(permissionGranted: false);
    final scheduler = DeviceLocalNotificationScheduler(gateway);

    expect(
      await scheduler.permissionStatus(),
      NotificationPermissionStatus.denied,
    );
    gateway.permissionGranted = true;
    expect(
      await scheduler.requestPermission(),
      NotificationPermissionStatus.granted,
    );
  });
}

const _preferences = NotificationPreferences(
  workoutReminderEnabled: true,
  workoutReminderTime: NotificationTime(hour: 18, minute: 0),
  mealReminderEnabled: false,
  mealReminderTime: NotificationTime(hour: 20, minute: 0),
  dailyCalorieReminderEnabled: true,
  dailyCalorieReminderTime: NotificationTime(hour: 21, minute: 0),
);

class _FakeGateway implements NotificationPlatformGateway {
  _FakeGateway({this.permissionGranted = true});

  bool permissionGranted;
  var initializeCalls = 0;
  final events = <String>[];
  final cancelledIds = <int>[];
  final scheduledIds = <int>[];
  final scheduledTimes = <int, NotificationTime>{};

  String? lastTimeFor(int id) => scheduledTimes[id]?.format();

  @override
  Future<void> initialize() async {
    initializeCalls++;
    events.add('initialize');
  }

  @override
  Future<bool> notificationsEnabled() async => permissionGranted;

  @override
  Future<bool> requestPermission() async => permissionGranted;

  @override
  Future<void> openNotificationSettings() async {
    events.add('settings');
  }

  @override
  Future<void> cancel(int id) async {
    events.add('cancel:$id');
    cancelledIds.add(id);
    scheduledTimes.remove(id);
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required NotificationTime time,
  }) async {
    events.add('schedule:$id:${time.format()}');
    scheduledIds.add(id);
    scheduledTimes[id] = time;
  }
}
