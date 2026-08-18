import 'dart:async';

import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/presentation/providers/exercise_providers.dart';
import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/domain/repositories/program_repository.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/programs/presentation/screens/program_day_editor_screen.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('loading ve error durumlarini gosterir', (tester) async {
    final pending = Completer<TrainingProgram?>();
    await _pump(tester, programFuture: pending.future);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    pending.completeError(StateError('load failed'));
    await tester.pumpAndSettle();
    expect(find.text('Program günü yüklenemedi.'), findsOneWidget);
  });

  testWidgets('strength hedeflerinde set tekrar ve dinlenme alanlarini acar', (
    tester,
  ) async {
    await _pumpEditor(tester, _programWith(_strength));

    await tester.tap(find.byKey(const ValueKey('edit-relation-id')));
    await tester.pumpAndSettle();

    expect(find.text('Set'), findsOneWidget);
    expect(find.text('Min tekrar'), findsOneWidget);
    expect(find.text('Maks tekrar'), findsOneWidget);
    expect(find.text('Dinlenme (saniye)'), findsOneWidget);
    expect(find.text('Süre (saniye)'), findsNothing);
  });

  for (final type in ['cardio', 'mobility']) {
    testWidgets('$type hedeflerinde sure mesafe ve dinlenme alanlarini acar', (
      tester,
    ) async {
      await _pumpEditor(tester, _programWith(_timed(type)));

      await tester.tap(find.byKey(const ValueKey('edit-relation-id')));
      await tester.pumpAndSettle();

      expect(find.text('Süre (saniye)'), findsOneWidget);
      expect(find.text('Mesafe (km, isteğe bağlı)'), findsOneWidget);
      expect(find.text('Dinlenme (saniye)'), findsOneWidget);
      expect(find.text('Min tekrar'), findsNothing);
    });
  }

  testWidgets('picker secimini hedef formundan sonra repositorye ekler', (
    tester,
  ) async {
    final repository = _Repository();
    await _pumpEditor(
      tester,
      _programWith(_strength),
      repository: repository,
      catalog: const [_catalog],
    );

    await tester.tap(find.byKey(const ValueKey('add-program-exercise')));
    await tester.pumpAndSettle();
    expect(find.text('Egzersiz seç'), findsOneWidget);

    await tester.tap(find.text('Treadmill Run'));
    await tester.pumpAndSettle();
    expect(find.text('Egzersiz hedefi'), findsOneWidget);
    expect(find.text('Süre (saniye)'), findsOneWidget);

    await tester.tap(find.text('Kaydet'));
    await tester.pumpAndSettle();

    expect(repository.addedDayId, 'day-id');
    expect(repository.addedInput?.exerciseId, 'run-id');
    expect(repository.addedInput?.targetDurationSeconds, 600);
  });

  testWidgets('son egzersiz de onay sonrasinda silinebilir', (tester) async {
    final repository = _Repository();
    await _pumpEditor(tester, _programWith(_strength), repository: repository);

    await tester.tap(find.byKey(const ValueKey('delete-relation-id')));
    await tester.pumpAndSettle();
    expect(find.text('Egzersizi sil?'), findsOneWidget);
    await tester.tap(find.text('Sil'));
    await tester.pumpAndSettle();

    expect(repository.deletedId, 'relation-id');
  });

  testWidgets('aktif workout sirasinda editor aksiyonlarini kilitler', (
    tester,
  ) async {
    await _pumpEditor(
      tester,
      _programWith(_strength),
      activeWorkout: _activeWorkout,
    );

    expect(
      find.text('Aktif antrenman sırasında program düzenlenemez.'),
      findsOneWidget,
    );
    final addButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey('add-program-exercise')),
    );
    final editButton = tester.widget<IconButton>(
      find.byKey(const ValueKey('edit-relation-id')),
    );
    expect(addButton.onPressed, isNull);
    expect(editButton.onPressed, isNull);
  });
}

Future<void> _pumpEditor(
  WidgetTester tester,
  TrainingProgram program, {
  _Repository? repository,
  WorkoutSessionModel? activeWorkout,
  List<ExerciseCatalogItem>? catalog,
}) {
  return _pump(
    tester,
    programFuture: Future.value(program),
    repository: repository,
    activeWorkout: activeWorkout,
    catalog: catalog,
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required Future<TrainingProgram?> programFuture,
  _Repository? repository,
  WorkoutSessionModel? activeWorkout,
  List<ExerciseCatalogItem>? catalog,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        programRepositoryProvider.overrideWithValue(
          repository ?? _Repository(),
        ),
        activeProgramProvider.overrideWith((ref) => programFuture),
        activeWorkoutProvider.overrideWith((ref) async => activeWorkout),
        if (catalog != null)
          exerciseCatalogProvider.overrideWith((ref) async => catalog),
      ],
      child: const MaterialApp(
        locale: Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ProgramDayEditorScreen(dayId: 'day-id'),
      ),
    ),
  );
  await tester.pump();
}

TrainingProgram _programWith(ProgramExercise exercise) => TrainingProgram(
  id: 'program-id',
  title: 'Program',
  description: 'Açıklama',
  goal: 'general_fitness',
  level: 'beginner',
  daysPerWeek: 1,
  equipment: const [],
  days: [
    ProgramDay(
      id: 'day-id',
      dayNumber: 1,
      title: 'Gün 1',
      description: null,
      exercises: [exercise],
    ),
  ],
);

const _strength = ProgramExercise(
  id: 'relation-id',
  exerciseId: 'bench-id',
  name: 'Bench Press',
  primaryMuscleGroup: 'Göğüs',
  equipment: 'Barbell',
  exerciseType: 'strength',
  sortOrder: 1,
  targetSets: 3,
  targetRepsMin: 8,
  targetRepsMax: 10,
  restSeconds: 90,
);

ProgramExercise _timed(String type) => ProgramExercise(
  id: 'relation-id',
  exerciseId: '$type-id',
  name: type == 'cardio' ? 'Koşu' : 'Mobilite',
  primaryMuscleGroup: 'Tüm Vücut',
  equipment: 'Vücut Ağırlığı',
  exerciseType: type,
  sortOrder: 1,
  targetSets: 1,
  targetDurationSeconds: 300,
  targetDistanceKm: type == 'cardio' ? 2 : null,
  restSeconds: 30,
);

const _catalog = ExerciseCatalogItem(
  id: 'run-id',
  name: 'Treadmill Run',
  slug: 'treadmill-run',
  primaryMuscleGroup: 'Kardiyo',
  secondaryMuscleGroups: ['Bacak'],
  equipment: 'Koşu Bandı',
  exerciseType: 'cardio',
  description: 'Koşu',
);

final _activeWorkout = WorkoutSessionModel(
  id: 'session-id',
  title: 'Antrenman',
  programName: 'Program',
  dayName: 'Gün 1',
  status: 'in_progress',
  startedAt: DateTime(2026, 8, 18),
  exercises: const [],
);

class _Repository implements ProgramRepository {
  String? addedDayId;
  ProgramExerciseInput? addedInput;
  String? deletedId;

  @override
  Future<Result<void>> addExercise(
    String programDayId,
    ProgramExerciseInput input,
  ) async {
    addedDayId = programDayId;
    addedInput = input;
    return const Success(null);
  }

  @override
  Future<Result<void>> deleteExercise(String programExerciseId) async {
    deletedId = programExerciseId;
    return const Success(null);
  }

  @override
  Future<Result<void>> updateExercise(
    String programExerciseId,
    ProgramExerciseInput input,
  ) async => const Success(null);

  @override
  Future<Result<String>> joinProgram(String templateId) =>
      throw UnimplementedError();
  @override
  Future<Result<TrainingProgram?>> loadActiveProgram() =>
      throw UnimplementedError();
  @override
  Future<Result<List<TrainingProgram>>> loadCatalog() =>
      throw UnimplementedError();
  @override
  Future<Result<TrainingProgram>> loadTemplate(String templateId) =>
      throw UnimplementedError();
}
