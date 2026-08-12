import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';

abstract interface class ExerciseRepository {
  Future<Result<List<ExerciseCatalogItem>>> loadActiveExercises();
}
