import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/domain/repositories/program_repository.dart';
import 'package:fittrack/features/programs/presentation/controllers/program_edit_controller.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'add update delete aktif programi yeniler, workoutu invalidate etmez',
    () async {
      final repository = _Repository();
      var programLoads = 0;
      var workoutLoads = 0;
      final container = ProviderContainer(
        overrides: [
          programRepositoryProvider.overrideWithValue(repository),
          activeProgramProvider.overrideWith((ref) async {
            programLoads++;
            return _program;
          }),
          activeWorkoutProvider.overrideWith((ref) async {
            workoutLoads++;
            return null;
          }),
        ],
      );
      addTearDown(container.dispose);
      final programSubscription = container.listen(
        activeProgramProvider,
        (previous, next) {},
        fireImmediately: true,
      );
      final workoutSubscription = container.listen(
        activeWorkoutProvider,
        (previous, next) {},
        fireImmediately: true,
      );
      addTearDown(programSubscription.close);
      addTearDown(workoutSubscription.close);
      await container.read(activeProgramProvider.future);
      await container.read(activeWorkoutProvider.future);
      await container.read(programEditControllerProvider.future);
      final controller = container.read(programEditControllerProvider.notifier);

      expect(await controller.addExercise('day-id', _input), isTrue);
      await container.read(activeProgramProvider.future);
      expect(await controller.updateExercise('relation-id', _input), isTrue);
      await container.read(activeProgramProvider.future);
      expect(await controller.deleteExercise('relation-id'), isTrue);
      await container.read(activeProgramProvider.future);

      expect(repository.addedDayId, 'day-id');
      expect(repository.updatedId, 'relation-id');
      expect(repository.deletedId, 'relation-id');
      expect(programLoads, 4);
      expect(workoutLoads, 1);
    },
  );

  test('aktif workout varken mutation repositorye ulasmaz', () async {
    final repository = _Repository();
    final container = ProviderContainer(
      overrides: [
        programRepositoryProvider.overrideWithValue(repository),
        activeWorkoutProvider.overrideWith((ref) async => _activeWorkout),
      ],
    );
    addTearDown(container.dispose);
    await container.read(programEditControllerProvider.future);

    final saved = await container
        .read(programEditControllerProvider.notifier)
        .addExercise('day-id', _input);

    expect(saved, isFalse);
    expect(repository.addedDayId, isNull);
    final state = container.read(programEditControllerProvider);
    expect(state.hasError, isTrue);
    expect(
      (state.error! as StateError).message,
      ProgramEditController.activeWorkoutMessage,
    );
  });
}

const _input = ProgramExerciseInput(
  exerciseId: 'bench-id',
  exerciseType: 'strength',
  targetSets: 3,
  targetRepsMin: 8,
  targetRepsMax: 10,
  restSeconds: 90,
);

const _program = TrainingProgram(
  id: 'program-id',
  title: 'Program',
  description: 'Açıklama',
  goal: 'muscle_gain',
  level: 'intermediate',
  daysPerWeek: 1,
  equipment: ['Barbell'],
  days: [],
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
  String? updatedId;
  String? deletedId;

  @override
  Future<Result<void>> addExercise(
    String programDayId,
    ProgramExerciseInput input,
  ) async {
    addedDayId = programDayId;
    return const Success(null);
  }

  @override
  Future<Result<void>> updateExercise(
    String programExerciseId,
    ProgramExerciseInput input,
  ) async {
    updatedId = programExerciseId;
    return const Success(null);
  }

  @override
  Future<Result<void>> deleteExercise(String programExerciseId) async {
    deletedId = programExerciseId;
    return const Success(null);
  }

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
