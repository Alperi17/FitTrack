import 'dart:async';

import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:fittrack/features/programs/domain/repositories/program_repository.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/programs/presentation/screens/program_detail_screen.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('aktif workout varken program değişikliğini engeller', (
    tester,
  ) async {
    final repository = _Repository();
    await _pumpDetail(
      tester,
      repository: repository,
      activeProgram: _currentProgram,
      activeWorkout: _activeWorkout,
    );

    await tester.tap(find.text('Bu programa katıl'));
    await tester.pump();

    expect(
      find.textContaining('Devam eden bir antrenmanın var'),
      findsOneWidget,
    );
    expect(repository.joinCalls, 0);
  });

  testWidgets('program değişikliğinde vazgeç ve onay davranışını uygular', (
    tester,
  ) async {
    final repository = _Repository();
    await _pumpDetail(
      tester,
      repository: repository,
      activeProgram: _currentProgram,
    );

    await tester.tap(find.text('Bu programa katıl'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Programı değiştir?'), findsOneWidget);

    await tester.tap(find.text('Vazgeç'));
    await tester.pumpAndSettle();
    expect(repository.joinCalls, 0);

    await tester.tap(find.text('Bu programa katıl'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Programı Değiştir'));
    await tester.pumpAndSettle();
    expect(repository.joinCalls, 1);
  });

  testWidgets('backend aktif workout hatasını kullanıcı mesajına çevirir', (
    tester,
  ) async {
    final repository = _Repository(
      joinResult: const Failure(
        DatabaseException('active_workout_exists', code: 'P0001'),
      ),
    );
    await _pumpDetail(tester, repository: repository);

    await tester.tap(find.text('Bu programa katıl'));
    await tester.pump();

    expect(
      find.textContaining('Devam eden bir antrenmanın var'),
      findsOneWidget,
    );
    expect(repository.joinCalls, 1);
  });

  testWidgets('devam eden mutation sırasında çift gönderimi engeller', (
    tester,
  ) async {
    final completer = Completer<Result<String>>();
    final repository = _Repository(pendingJoin: completer);
    await _pumpDetail(tester, repository: repository);

    await tester.tap(find.text('Bu programa katıl'));
    await tester.tap(find.text('Bu programa katıl'), warnIfMissed: false);
    await tester.pump();

    expect(repository.joinCalls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(const Success('new-user-program'));
    await tester.pumpAndSettle();
  });
}

Future<void> _pumpDetail(
  WidgetTester tester, {
  required _Repository repository,
  TrainingProgram? activeProgram,
  WorkoutSessionModel? activeWorkout,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        programRepositoryProvider.overrideWithValue(repository),
        activeProgramProvider.overrideWith((ref) async => activeProgram),
        activeWorkoutProvider.overrideWith((ref) async => activeWorkout),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const ProgramDetailScreen(templateId: 'new-template'),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

class _Repository implements ProgramRepository {
  _Repository({this.joinResult, this.pendingJoin});

  final Result<String>? joinResult;
  final Completer<Result<String>>? pendingJoin;
  int joinCalls = 0;

  @override
  Future<Result<void>> addExercise(String dayId, ProgramExerciseInput input) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> updateExercise(String id, ProgramExerciseInput input) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> deleteExercise(String id) => throw UnimplementedError();

  @override
  Future<Result<String>> joinProgram(String templateId) {
    joinCalls++;
    return pendingJoin?.future ??
        Future.value(joinResult ?? const Success('new-user-program'));
  }

  @override
  Future<Result<TrainingProgram?>> loadActiveProgram() async =>
      const Success(null);

  @override
  Future<Result<List<TrainingProgram>>> loadCatalog() async =>
      const Success([_newProgram]);

  @override
  Future<Result<TrainingProgram>> loadTemplate(String templateId) async =>
      const Success(_newProgram);
}

const _newProgram = TrainingProgram(
  id: 'new-template',
  title: 'Yeni Program',
  description: 'Yeni program açıklaması',
  goal: 'muscle_gain',
  level: 'intermediate',
  daysPerWeek: 3,
  splitType: 'full_body',
  equipment: ['Dumbbell'],
  days: [],
);

const _currentProgram = TrainingProgram(
  id: 'current-user-program',
  sourceTemplateId: 'current-template',
  title: 'Mevcut Program',
  description: 'Aktif program',
  goal: 'general_fitness',
  level: 'beginner',
  daysPerWeek: 3,
  splitType: 'full_body',
  equipment: ['Dumbbell'],
  days: [],
);

final _activeWorkout = WorkoutSessionModel(
  id: 'active-workout',
  title: 'Bugünkü antrenman',
  programName: 'Mevcut Program',
  dayName: 'Gün 1',
  status: 'in_progress',
  startedAt: DateTime(2026, 8, 13),
  exercises: const [],
);
