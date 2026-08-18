import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:fittrack/features/notifications/data/services/local_notification_scheduler.dart';
import 'package:fittrack/features/notifications/domain/models/notification_preferences.dart';
import 'package:fittrack/features/notifications/domain/repositories/notification_repository.dart';
import 'package:fittrack/features/notifications/presentation/providers/notification_providers.dart';
import 'package:fittrack/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('loading state gösterilir', (tester) async {
    await _pump(tester, preferences: const AsyncLoading(), settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('üç reminder toggle ve saatlerini gösterir', (tester) async {
    await _pump(tester);

    expect(find.byKey(const Key('workout-reminder-toggle')), findsOneWidget);
    expect(find.byKey(const Key('meal-reminder-toggle')), findsOneWidget);
    expect(find.byKey(const Key('calorie-reminder-toggle')), findsOneWidget);
    expect(find.text('18:00'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
    expect(find.text('21:00'), findsOneWidget);
  });

  testWidgets('error state retry aksiyonu gösterir', (tester) async {
    await _pump(
      tester,
      preferences: AsyncError(StateError('load failed'), StackTrace.current),
    );

    expect(find.text('Bildirim tercihleri yüklenemedi.'), findsOneWidget);
    expect(find.text('Tekrar dene'), findsOneWidget);
  });

  testWidgets('permission denied durumu ve settings aksiyonu gösterilir', (
    tester,
  ) async {
    final scheduler = _FakeScheduler(
      permission: NotificationPermissionStatus.denied,
    );
    await _pump(tester, scheduler: scheduler);

    expect(find.text('Bildirim izni kapalı'), findsOneWidget);
    await tester.tap(find.byKey(const Key('open-notification-settings')));
    await tester.pump();

    expect(scheduler.settingsOpens, 1);
  });

  testWidgets('saat butonu Türkçe time picker açar', (tester) async {
    await _pump(tester);

    await tester.tap(find.byKey(const Key('workout-reminder-time')));
    await tester.pumpAndSettle();

    expect(find.byType(TimePickerDialog), findsOneWidget);
    expect(find.text('Vazgeç'), findsOneWidget);
  });

  testWidgets('toggle değişimi tek save payloadına aktarılır', (tester) async {
    final repository = _FakeRepository();
    final scheduler = _FakeScheduler();
    await _pump(tester, repository: repository, scheduler: scheduler);

    await tester.tap(find.byKey(const Key('meal-reminder-toggle')));
    await tester.scrollUntilVisible(
      find.byKey(const Key('save-notification-preferences')),
      350,
    );
    await tester.tap(find.byKey(const Key('save-notification-preferences')));
    await tester.pumpAndSettle();

    expect(repository.updates, 1);
    expect(repository.lastUpdate?.mealReminderEnabled, isTrue);
    expect(scheduler.reconciles, 1);
    expect(find.text('Bildirim tercihleri kaydedildi.'), findsOneWidget);
  });

  testWidgets('Dashboard Bildirimler butonu NotificationsScreen açar', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1080, 1920));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          dashboardSummaryProvider.overrideWithValue(
            const AsyncData(_dashboard),
          ),
          notificationPreferencesProvider.overrideWithValue(
            const AsyncData(_preferences),
          ),
          notificationPermissionProvider.overrideWithValue(
            const AsyncData(NotificationPermissionStatus.granted),
          ),
        ],
        child: _app(
          const MediaQuery(
            data: MediaQueryData(
              size: Size(1080, 1920),
              textScaler: TextScaler.noScaling,
            ),
            child: DashboardScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    tester.takeException();

    await tester.tap(find.byTooltip('Bildirimler'));
    await tester.pumpAndSettle();

    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(find.text('Antrenman Hatırlatması'), findsOneWidget);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  AsyncValue<NotificationPreferences> preferences = const AsyncData(
    _preferences,
  ),
  NotificationRepository? repository,
  _FakeScheduler? scheduler,
  bool settle = true,
}) async {
  final fakeScheduler = scheduler ?? _FakeScheduler();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        notificationPreferencesProvider.overrideWithValue(preferences),
        notificationPermissionProvider.overrideWithValue(
          AsyncData(fakeScheduler.permission),
        ),
        notificationRepositoryProvider.overrideWithValue(
          repository ?? _FakeRepository(),
        ),
        localNotificationSchedulerProvider.overrideWithValue(fakeScheduler),
      ],
      child: _app(const NotificationsScreen()),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

MaterialApp _app(Widget home) => MaterialApp(
  locale: const Locale('tr'),
  theme: AppTheme.light,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);

const _preferences = NotificationPreferences(
  workoutReminderEnabled: true,
  workoutReminderTime: NotificationTime(hour: 18, minute: 0),
  mealReminderEnabled: false,
  mealReminderTime: NotificationTime(hour: 20, minute: 0),
  dailyCalorieReminderEnabled: true,
  dailyCalorieReminderTime: NotificationTime(hour: 21, minute: 0),
);

const _dashboard = DashboardSummary(
  displayName: 'Alper',
  calorieTarget: 2400,
  consumedCalories: 500,
  proteinTarget: 170,
  consumedProtein: 40,
  carbohydrateTarget: 280,
  consumedCarbohydrate: 60,
  fatTarget: 70,
  consumedFat: 20,
  waterTargetMl: 3000,
  consumedWaterMl: 1000,
  todayWorkoutProgramDayId: null,
  todayWorkoutTitle: null,
  todayWorkoutExerciseCount: 0,
  currentWeightKg: 82,
  targetWeightKg: 78,
  completedWorkoutsThisWeek: 1,
);

class _FakeRepository implements NotificationRepository {
  var updates = 0;
  NotificationPreferences? lastUpdate;

  @override
  Future<Result<NotificationPreferences>> getPreferences() async =>
      const Success(_preferences);

  @override
  Future<Result<void>> updatePreferences(
    NotificationPreferences preferences,
  ) async {
    updates++;
    lastUpdate = preferences;
    return const Success(null);
  }
}

class _FakeScheduler implements LocalNotificationScheduler {
  _FakeScheduler({this.permission = NotificationPermissionStatus.granted});

  NotificationPermissionStatus permission;
  var reconciles = 0;
  var settingsOpens = 0;

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationPermissionStatus> permissionStatus() async => permission;

  @override
  Future<NotificationPermissionStatus> requestPermission() async => permission;

  @override
  Future<void> openNotificationSettings() async {
    settingsOpens++;
  }

  @override
  Future<void> reconcile(NotificationPreferences preferences) async {
    reconciles++;
  }

  @override
  Future<void> cancelManagedNotifications() async {}
}
