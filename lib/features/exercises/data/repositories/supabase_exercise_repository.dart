import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/exercises/data/services/exercise_service.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_detail.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_media.dart';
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

  @override
  Future<Result<ExerciseDetail?>> loadExerciseDetail(String exerciseId) {
    return guard(() async {
      final data = await _service.loadExerciseDetail(exerciseId);
      if (data == null || data.exercise['is_active'] == false) return null;

      final media =
          data.media
              .where((raw) => raw['is_active'] != false)
              .map(_mapMedia)
              .toList(growable: false)
            ..sort((first, second) {
              final order = first.sortOrder.compareTo(second.sortOrder);
              return order != 0 ? order : first.id.compareTo(second.id);
            });

      return _mapExerciseDetail(data.exercise, media);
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

  static ExerciseDetail _mapExerciseDetail(
    Map<String, dynamic> raw,
    List<ExerciseMedia> media,
  ) {
    return ExerciseDetail(
      id: raw['id'] as String,
      name: raw['name'] as String,
      slug: raw['slug'] as String,
      primaryMuscleGroup: raw['primary_muscle_group'] as String,
      secondaryMuscleGroups: (raw['secondary_muscle_groups'] as List<dynamic>)
          .cast<String>(),
      equipment: raw['equipment'] as String,
      exerciseType: raw['exercise_type'] as String,
      description: raw['description'] as String,
      difficulty: raw['difficulty'] as String?,
      instructions: switch (raw['instructions']) {
        final List<dynamic> values => values.cast<String>(),
        _ => null,
      },
      isActive: raw['is_active'] as bool,
      media: media,
    );
  }

  static ExerciseMedia _mapMedia(Map<String, dynamic> raw) {
    return ExerciseMedia(
      id: raw['id'] as String,
      exerciseId: raw['exercise_id'] as String,
      mediaType: raw['media_type'] as String,
      storagePath: raw['storage_path'] as String,
      url: raw['public_url'] as String? ?? raw['storage_path'] as String,
      thumbnailPath: raw['thumbnail_path'] as String?,
      sortOrder: (raw['sort_order'] as num).toInt(),
      isActive: raw['is_active'] as bool,
    );
  }
}
