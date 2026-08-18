import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WorkoutController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<String?> startWorkout(String programDayId) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    final result = await ref
        .read(workoutRepositoryProvider)
        .startWorkout(programDayId);
    return switch (result) {
      Success<String>(:final data) => _started(data),
      Failure<String>(:final error) => _fail<String?>(error),
    };
  }

  Future<bool> completeSet(
    String sessionId,
    String setId,
    WorkoutSetInput input,
  ) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(workoutRepositoryProvider)
        .completeSet(setId, input);
    return switch (result) {
      Success<void>() => _setCompleted(sessionId),
      Failure<void>(:final error) => _fail<bool>(error) ?? false,
    };
  }

  Future<bool> cancelWorkout(String sessionId) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(workoutRepositoryProvider)
        .cancelWorkout(sessionId);
    return switch (result) {
      Success<void>() => _cancelled(sessionId),
      Failure<void>(:final error) => _fail<bool>(error) ?? false,
    };
  }

  Future<WorkoutSummary?> completeWorkout(String sessionId) async {
    if (state.isLoading) return null;
    state = const AsyncLoading();
    final result = await ref
        .read(workoutRepositoryProvider)
        .completeWorkout(sessionId);
    return switch (result) {
      Success<WorkoutSummary>(:final data) => _completed(sessionId, data),
      Failure<WorkoutSummary>(:final error) => _fail<WorkoutSummary?>(error),
    };
  }

  String _started(String sessionId) {
    state = const AsyncData(null);
    ref.invalidate(activeWorkoutProvider);
    ref.invalidate(workoutSessionProvider(sessionId));
    return sessionId;
  }

  bool _setCompleted(String sessionId) {
    state = const AsyncData(null);
    ref.invalidate(activeWorkoutProvider);
    ref.invalidate(workoutSessionProvider(sessionId));
    return true;
  }

  bool _cancelled(String sessionId) {
    state = const AsyncData(null);
    ref.invalidate(activeWorkoutProvider);
    ref.invalidate(workoutSessionProvider(sessionId));
    return true;
  }

  WorkoutSummary _completed(String sessionId, WorkoutSummary summary) {
    state = const AsyncData(null);
    ref.invalidate(activeWorkoutProvider);
    ref.invalidate(workoutSessionProvider(sessionId));
    ref.invalidate(dashboardSummaryProvider);
    ref.invalidate(progressSummaryProvider);
    ref.invalidate(gamificationSummaryProvider);
    return summary;
  }

  T? _fail<T>(Object error) {
    state = AsyncError(error, StackTrace.current);
    return null;
  }
}

final workoutControllerProvider =
    AsyncNotifierProvider<WorkoutController, void>(WorkoutController.new);
