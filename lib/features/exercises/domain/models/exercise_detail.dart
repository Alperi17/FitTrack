import 'package:fittrack/features/exercises/domain/models/exercise_media.dart';

class ExerciseDetail {
  const ExerciseDetail({
    required this.id,
    required this.name,
    required this.slug,
    required this.primaryMuscleGroup,
    required this.secondaryMuscleGroups,
    required this.equipment,
    required this.exerciseType,
    required this.description,
    required this.difficulty,
    required this.instructions,
    required this.isActive,
    required this.media,
  });

  final String id;
  final String name;
  final String slug;
  final String primaryMuscleGroup;
  final List<String> secondaryMuscleGroups;
  final String equipment;
  final String exerciseType;
  final String description;
  final String? difficulty;
  final List<String>? instructions;
  final bool isActive;
  final List<ExerciseMedia> media;
}
