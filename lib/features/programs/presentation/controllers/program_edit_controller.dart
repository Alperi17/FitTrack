import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgramEditController extends AsyncNotifier<void> {
  static const activeWorkoutMessage =
      'Aktif antrenman sırasında program düzenlenemez.';

  @override
  Future<void> build() async {}

  Future<bool> addExercise(
    String programDayId,
    ProgramExerciseInput input,
  ) async {
    if (!await _canMutate()) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(programRepositoryProvider)
        .addExercise(programDayId, input);
    return _finish(result);
  }

  Future<bool> updateExercise(
    String programExerciseId,
    ProgramExerciseInput input,
  ) async {
    if (!await _canMutate()) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(programRepositoryProvider)
        .updateExercise(programExerciseId, input);
    return _finish(result);
  }

  Future<bool> deleteExercise(String programExerciseId) async {
    if (!await _canMutate()) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(programRepositoryProvider)
        .deleteExercise(programExerciseId);
    return _finish(result);
  }

  Future<bool> _canMutate() async {
    if (state.isLoading) return false;
    try {
      final activeWorkout = await ref.read(activeWorkoutProvider.future);
      if (activeWorkout == null) return true;
      state = AsyncError(StateError(activeWorkoutMessage), StackTrace.current);
      return false;
    } on Object catch (error, stackTrace) {
      state = AsyncError(error, stackTrace);
      return false;
    }
  }

  bool _finish(Result<void> result) {
    return switch (result) {
      Success<void>() => _complete(),
      Failure<void>(:final error) => _fail(error),
    };
  }

  bool _complete() {
    state = const AsyncData(null);
    ref.invalidate(activeProgramProvider);
    return true;
  }

  bool _fail(Object error) {
    state = AsyncError(error, StackTrace.current);
    return false;
  }
}

final programEditControllerProvider =
    AsyncNotifierProvider<ProgramEditController, void>(
      ProgramEditController.new,
    );
