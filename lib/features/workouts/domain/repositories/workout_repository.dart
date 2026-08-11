import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';

abstract interface class WorkoutRepository {
  Future<Result<WorkoutSessionModel?>> loadActiveWorkout();

  Future<Result<WorkoutSessionModel>> loadWorkout(String sessionId);

  Future<Result<String>> startWorkout(String programDayId);

  Future<Result<void>> completeSet(String setId, WorkoutSetInput input);

  Future<Result<void>> cancelWorkout(String sessionId);

  Future<Result<WorkoutSummary>> completeWorkout(String sessionId);
}
