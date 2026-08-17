import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_detail.dart';

abstract interface class ExerciseRepository {
  Future<Result<List<ExerciseCatalogItem>>> loadActiveExercises();

  Future<Result<ExerciseDetail?>> loadExerciseDetail(String exerciseId);
}
