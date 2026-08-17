import 'package:fittrack/features/notifications/domain/models/notification_preferences.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

enum NotificationPermissionStatus { granted, denied }

abstract interface class LocalNotificationScheduler {
  Future<void> initialize();

  Future<NotificationPermissionStatus> permissionStatus();

  Future<NotificationPermissionStatus> requestPermission();

  Future<void> openNotificationSettings();

  Future<void> reconcile(NotificationPreferences preferences);

  Future<void> cancelManagedNotifications();
}

abstract interface class NotificationPlatformGateway {
  Future<void> initialize();

  Future<bool> notificationsEnabled();

  Future<bool> requestPermission();

  Future<void> openNotificationSettings();

  Future<void> cancel(int id);

  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required NotificationTime time,
  });
}

class DeviceLocalNotificationScheduler implements LocalNotificationScheduler {
  DeviceLocalNotificationScheduler(this._gateway);

  static const workoutNotificationId = 8301;
  static const mealNotificationId = 8302;
  static const calorieNotificationId = 8303;
  static const managedNotificationIds = [
    workoutNotificationId,
    mealNotificationId,
    calorieNotificationId,
  ];

  final NotificationPlatformGateway _gateway;
  var _initialized = false;

  @override
  Future<void> initialize() async {
    if (_initialized) return;
    await _gateway.initialize();
    _initialized = true;
  }

  @override
  Future<NotificationPermissionStatus> permissionStatus() async {
    await initialize();
    return await _gateway.notificationsEnabled()
        ? NotificationPermissionStatus.granted
        : NotificationPermissionStatus.denied;
  }

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    await initialize();
    return await _gateway.requestPermission()
        ? NotificationPermissionStatus.granted
        : NotificationPermissionStatus.denied;
  }

  @override
  Future<void> openNotificationSettings() async {
    await initialize();
    await _gateway.openNotificationSettings();
  }

  @override
  Future<void> reconcile(NotificationPreferences preferences) async {
    await initialize();
    await cancelManagedNotifications();
    if (preferences.workoutReminderEnabled) {
      await _gateway.scheduleDaily(
        id: workoutNotificationId,
        title: 'Antrenman zamanı',
        body: 'Bugünkü antrenmanını tamamlamak için hazır mısın?',
        time: preferences.workoutReminderTime,
      );
    }
    if (preferences.mealReminderEnabled) {
      await _gateway.scheduleDaily(
        id: mealNotificationId,
        title: 'Öğün hatırlatması',
        body: 'Öğününü FitTrack’e kaydetmeyi unutma.',
        time: preferences.mealReminderTime,
      );
    }
    if (preferences.dailyCalorieReminderEnabled) {
      await _gateway.scheduleDaily(
        id: calorieNotificationId,
        title: 'Günlük kalori kontrolü',
        body: 'Günün kalori ve makro durumunu kontrol et.',
        time: preferences.dailyCalorieReminderTime,
      );
    }
  }

  @override
  Future<void> cancelManagedNotifications() async {
    await initialize();
    for (final id in managedNotificationIds) {
      await _gateway.cancel(id);
    }
  }
}

class FlutterLocalNotificationGateway implements NotificationPlatformGateway {
  FlutterLocalNotificationGateway({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _channel = AndroidNotificationChannel(
    'fittrack_reminders',
    'FitTrack Hatırlatmaları',
    description: 'Antrenman, öğün ve günlük kalori hatırlatmaları',
    importance: Importance.defaultImportance,
  );
  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'fittrack_reminders',
      'FitTrack Hatırlatmaları',
      channelDescription: 'Antrenman, öğün ve günlük kalori hatırlatmaları',
      icon: 'ic_stat_fittrack',
    ),
  );

  final FlutterLocalNotificationsPlugin _plugin;
  late final tz.Location _location;
  var _isAndroid = false;

  @override
  Future<void> initialize() async {
    tz_data.initializeTimeZones();
    _location = tz.getLocation('Europe/Istanbul');
    _isAndroid = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    if (!_isAndroid) return;

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_fittrack'),
      ),
    );
    await _androidPlugin?.createNotificationChannel(_channel);
  }

  AndroidFlutterLocalNotificationsPlugin? get _androidPlugin => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  @override
  Future<bool> notificationsEnabled() async {
    if (!_isAndroid) return false;
    return await _androidPlugin?.areNotificationsEnabled() ?? false;
  }

  @override
  Future<bool> requestPermission() async {
    if (!_isAndroid) return false;
    return await _androidPlugin?.requestNotificationsPermission() ?? false;
  }

  @override
  Future<void> openNotificationSettings() async {
    if (!_isAndroid) return;
    await _androidPlugin?.openAppNotificationSettings();
  }

  @override
  Future<void> cancel(int id) async {
    if (!_isAndroid) return;
    await _plugin.cancel(id: id);
  }

  @override
  Future<void> scheduleDaily({
    required int id,
    required String title,
    required String body,
    required NotificationTime time,
  }) async {
    if (!_isAndroid) return;
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: _nextOccurrence(time),
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  tz.TZDateTime _nextOccurrence(NotificationTime time) {
    final now = tz.TZDateTime.now(_location);
    var scheduled = tz.TZDateTime(
      _location,
      now.year,
      now.month,
      now.day,
      time.hour,
      time.minute,
    );
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
