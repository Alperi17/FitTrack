import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgramActionController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> joinProgram(String templateId) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(programRepositoryProvider)
        .joinProgram(templateId);
    return switch (result) {
      Success<String>() => _completeJoin(),
      Failure<String>(:final error) => _fail(error),
    };
  }

  bool _completeJoin() {
    state = const AsyncData(null);
    ref.invalidate(activeProgramProvider);
    ref.invalidate(activeWorkoutProvider);
    ref.invalidate(dashboardSummaryProvider);
    return true;
  }

  bool _fail(Object error) {
    state = AsyncError(error, StackTrace.current);
    return false;
  }
}

final programActionControllerProvider =
    AsyncNotifierProvider<ProgramActionController, void>(
      ProgramActionController.new,
    );
