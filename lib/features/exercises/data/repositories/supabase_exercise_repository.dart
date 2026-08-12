import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/exercises/data/services/exercise_service.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/domain/repositories/exercise_repository.dart';

class SupabaseExerciseRepository extends RepositoryBase
    implements ExerciseRepository {
  const SupabaseExerciseRepository(this._service);

  final ExerciseDataSource _service;

  @override
  Future<Result<List<ExerciseCatalogItem>>> loadActiveExercises() {
    return guard(() async {
      final rows = await _service.loadActiveExercises();
      return rows
          .where((raw) => raw['is_active'] != false)
          .map(_mapExercise)
          .toList(growable: false);
    });
  }

  static ExerciseCatalogItem _mapExercise(Map<String, dynamic> raw) {
    return ExerciseCatalogItem(
      id: raw['id'] as String,
      name: raw['name'] as String,
      slug: raw['slug'] as String,
      primaryMuscleGroup: raw['primary_muscle_group'] as String,
      secondaryMuscleGroups: (raw['secondary_muscle_groups'] as List<dynamic>)
          .cast<String>(),
      equipment: raw['equipment'] as String,
      exerciseType: raw['exercise_type'] as String,
      description: raw['description'] as String,
    );
  }
}
