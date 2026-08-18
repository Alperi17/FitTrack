import 'dart:async';

import 'package:fittrack/app/router/app_router.dart';
import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/domain/repositories/workout_repository.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('active workout loading durumunu gosterir', (tester) async {
    final pending = Completer<WorkoutSessionModel?>();
    await _pumpDashboard(
      tester,
      repository: _WorkoutRepository(),
      activeWorkout: (ref) => pending.future,
    );
    await tester.pump();
    expect(find.text('Aktif antrenman kontrol ediliyor.'), findsOneWidget);
  });

  testWidgets('active workout error durumunu gosterir', (tester) async {
    await _pumpDashboard(
      tester,
      repository: _WorkoutRepository(),
      activeWorkout: (ref) async => throw StateError('load failed'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Aktif antrenman durumu yüklenemedi.'), findsOneWidget);
    expect(find.byKey(const Key('retry-active-workout')), findsOneWidget);
  });

  testWidgets(
    'active workout plana oncelik verir ve dogru route ile devam eder',
    (tester) async {
      await _pumpDashboard(
        tester,
        repository: _WorkoutRepository(),
        activeWorkout: (ref) async => _activeWorkout,
      );
      await tester.pumpAndSettle();

      expect(find.text('Eski gün'), findsOneWidget);
      expect(find.text('1/2 set tamamlandı'), findsOneWidget);
      expect(find.byKey(const Key('start-workout')), findsNothing);
      await _tapVisible(tester, find.byKey(const Key('resume-workout')));
      await tester.pumpAndSettle();

      expect(find.text('workout-active-session'), findsOneWidget);
    },
  );

  testWidgets('planli gun dogru programDayId ile workout baslatir', (
    tester,
  ) async {
    final repository = _WorkoutRepository();
    await _pumpDashboard(
      tester,
      repository: repository,
      activeWorkout: (ref) async => null,
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.byKey(const Key('start-workout')));
    await tester.pumpAndSettle();

    expect(repository.lastProgramDayId, 'today-day');
    expect(repository.startCalls, 1);
    expect(find.text('workout-new-session'), findsOneWidget);
  });

  testWidgets('start loading ikinci submiti engeller', (tester) async {
    final completer = Completer<Result<String>>();
    final repository = _WorkoutRepository(startResult: completer.future);
    await _pumpDashboard(
      tester,
      repository: repository,
      activeWorkout: (ref) async => null,
    );
    await tester.pumpAndSettle();
    final button = find.byKey(const Key('start-workout'));

    await _tapVisible(tester, button);
    await tester.pump();
    await tester.tap(button);
    await tester.pump();

    expect(repository.startCalls, 1);
    final widget = tester.widget<FilledButton>(button);
    expect(widget.onPressed, isNull);

    completer.complete(const Success('new-session'));
    await tester.pumpAndSettle();
  });

  testWidgets('start hatasi SnackBar gosterir ve dashboardda kalir', (
    tester,
  ) async {
    final repository = _WorkoutRepository(
      startResult: Future.value(
        const Failure(DatabaseException('Workout başlatılamadı.')),
      ),
    );
    await _pumpDashboard(
      tester,
      repository: repository,
      activeWorkout: (ref) async => null,
    );
    await tester.pumpAndSettle();

    await _tapVisible(tester, find.byKey(const Key('start-workout')));
    await tester.pump();

    expect(find.text('Antrenman başlatılamadı. Tekrar dene.'), findsOneWidget);
    expect(find.text('Merhaba, QA'), findsOneWidget);
  });

  testWidgets('rest day durumunda workout aksiyonu gostermez', (tester) async {
    await _pumpDashboard(
      tester,
      repository: _WorkoutRepository(),
      summary: _summary.copyWithRestDay(),
      activeWorkout: (ref) async => null,
    );
    await tester.pumpAndSettle();

    expect(find.text('Bugün dinlenme günü'), findsOneWidget);
    expect(find.byKey(const Key('start-workout')), findsNothing);
    expect(find.byKey(const Key('resume-workout')), findsNothing);
  });

  testWidgets('gamification hatasi Dashboard verisini etkilemez', (
    tester,
  ) async {
    await _pumpDashboard(
      tester,
      repository: _WorkoutRepository(),
      activeWorkout: (ref) async => null,
      gamification: (ref) async => throw StateError('gamification failed'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Merhaba, QA'), findsOneWidget);
    expect(find.byKey(const Key('gamification-error')), findsOneWidget);
  });

  testWidgets('pull-to-refresh gamification verisini yeniler', (tester) async {
    var loads = 0;
    await _pumpDashboard(
      tester,
      repository: _WorkoutRepository(),
      activeWorkout: (ref) async => null,
      gamification: (ref) async {
        loads++;
        return _gamification;
      },
    );
    await tester.pumpAndSettle();
    expect(loads, 1);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, 500));
    await tester.pumpAndSettle();

    expect(loads, 2);
  });
}

typedef _ActiveWorkoutBuilder = Future<WorkoutSessionModel?> Function(Ref ref);
typedef _GamificationBuilder = Future<GamificationSummary> Function(Ref ref);

Future<void> _pumpDashboard(
  WidgetTester tester, {
  required _WorkoutRepository repository,
  required _ActiveWorkoutBuilder activeWorkout,
  _GamificationBuilder? gamification,
  DashboardSummary summary = _summary,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(800, 1400);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const Scaffold(body: DashboardScreen()),
      ),
      GoRoute(
        path: AppRoutes.workoutPattern,
        builder: (context, state) => Scaffold(
          body: Text('workout-${state.pathParameters['sessionId']}'),
        ),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [
        dashboardSummaryProvider.overrideWith((ref) async => summary),
        workoutRepositoryProvider.overrideWithValue(repository),
        activeWorkoutProvider.overrideWith(activeWorkout),
        gamificationSummaryProvider.overrideWith(
          gamification ?? (ref) async => _gamification,
        ),
      ],
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    400,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.tap(finder);
}

const _summary = DashboardSummary(
  displayName: 'QA',
  calorieTarget: 2200,
  consumedCalories: 800,
  proteinTarget: 150,
  consumedProtein: 70,
  carbohydrateTarget: 230,
  consumedCarbohydrate: 90,
  fatTarget: 70,
  consumedFat: 30,
  waterTargetMl: 2500,
  consumedWaterMl: 1000,
  todayWorkoutProgramDayId: 'today-day',
  todayWorkoutTitle: 'Bugünkü bacak',
  todayWorkoutExerciseCount: 5,
  currentWeightKg: 80,
  targetWeightKg: 75,
  completedWorkoutsThisWeek: 2,
);

extension on DashboardSummary {
  DashboardSummary copyWithRestDay() => DashboardSummary(
    displayName: displayName,
    calorieTarget: calorieTarget,
    consumedCalories: consumedCalories,
    proteinTarget: proteinTarget,
    consumedProtein: consumedProtein,
    carbohydrateTarget: carbohydrateTarget,
    consumedCarbohydrate: consumedCarbohydrate,
    fatTarget: fatTarget,
    consumedFat: consumedFat,
    waterTargetMl: waterTargetMl,
    consumedWaterMl: consumedWaterMl,
    todayWorkoutProgramDayId: null,
    todayWorkoutTitle: null,
    todayWorkoutExerciseCount: 0,
    currentWeightKg: currentWeightKg,
    targetWeightKg: targetWeightKg,
    completedWorkoutsThisWeek: completedWorkoutsThisWeek,
  );
}

final _activeWorkout = WorkoutSessionModel(
  id: 'active-session',
  title: 'Eski workout',
  programName: 'Program',
  dayName: 'Eski gün',
  status: 'in_progress',
  startedAt: DateTime(2026, 8, 17),
  exercises: const [
    WorkoutExercise(
      id: 'session-exercise',
      exerciseId: 'exercise',
      name: 'Squat',
      exerciseType: 'strength',
      sortOrder: 1,
      restSeconds: 90,
      sets: [
        WorkoutSetEntry(id: 'set-1', setNumber: 1, isCompleted: true),
        WorkoutSetEntry(id: 'set-2', setNumber: 2, isCompleted: false),
      ],
    ),
  ],
);

const _gamification = GamificationSummary(
  totalXp: 100,
  level: 1,
  currentLevelXp: 100,
  nextLevelXp: 500,
  weeklyStreak: 1,
  achievements: [
    Achievement(type: AchievementType.firstStep, isUnlocked: true),
    Achievement(type: AchievementType.consistency, isUnlocked: false),
    Achievement(type: AchievementType.nutritionTracker, isUnlocked: false),
    Achievement(type: AchievementType.hydrationRoutine, isUnlocked: false),
    Achievement(type: AchievementType.bodyAnalyst, isUnlocked: false),
  ],
);

class _WorkoutRepository implements WorkoutRepository {
  _WorkoutRepository({Future<Result<String>>? startResult})
    : _startResult = startResult ?? Future.value(const Success('new-session'));

  final Future<Result<String>> _startResult;
  var startCalls = 0;
  String? lastProgramDayId;

  @override
  Future<Result<String>> startWorkout(String programDayId) {
    startCalls++;
    lastProgramDayId = programDayId;
    return _startResult;
  }

  @override
  Future<Result<void>> cancelWorkout(String sessionId) =>
      throw UnimplementedError();

  @override
  Future<Result<WorkoutSummary>> completeWorkout(String sessionId) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> completeSet(String setId, WorkoutSetInput input) =>
      throw UnimplementedError();

  @override
  Future<Result<WorkoutSessionModel?>> loadActiveWorkout() =>
      throw UnimplementedError();

  @override
  Future<Result<WorkoutSessionModel>> loadWorkout(String sessionId) =>
      throw UnimplementedError();
}
