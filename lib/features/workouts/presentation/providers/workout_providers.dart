import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/workouts/data/repositories/supabase_workout_repository.dart';
import 'package:fittrack/features/workouts/data/services/workout_service.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/domain/repositories/workout_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final workoutServiceProvider = Provider<WorkoutDataSource>((ref) {
  return WorkoutService(ref.watch(supabaseClientProvider));
});

final workoutRepositoryProvider = Provider<WorkoutRepository>((ref) {
  return SupabaseWorkoutRepository(ref.watch(workoutServiceProvider));
});

final activeWorkoutProvider = FutureProvider<WorkoutSessionModel?>((ref) async {
  final result = await ref.watch(workoutRepositoryProvider).loadActiveWorkout();
  return switch (result) {
    Success<WorkoutSessionModel?>(:final data) => data,
    Failure<WorkoutSessionModel?>(:final error) => throw error,
  };
});

final workoutSessionProvider =
    FutureProvider.family<WorkoutSessionModel, String>((ref, sessionId) async {
      final result = await ref
          .watch(workoutRepositoryProvider)
          .loadWorkout(sessionId);
      return switch (result) {
        Success<WorkoutSessionModel>(:final data) => data,
        Failure<WorkoutSessionModel>(:final error) => throw error,
      };
    });
