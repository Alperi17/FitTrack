import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';

abstract interface class ProgramRepository {
  Future<Result<List<TrainingProgram>>> loadCatalog();

  Future<Result<TrainingProgram>> loadTemplate(String templateId);

  Future<Result<TrainingProgram?>> loadActiveProgram();

  Future<Result<String>> joinProgram(String templateId);

  Future<Result<void>> addExercise(
    String programDayId,
    ProgramExerciseInput input,
  );

  Future<Result<void>> updateExercise(
    String programExerciseId,
    ProgramExerciseInput input,
  );

  Future<Result<void>> deleteExercise(String programExerciseId);
}
