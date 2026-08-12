class ExerciseCatalogItem {
  const ExerciseCatalogItem({
    required this.id,
    required this.name,
    required this.slug,
    required this.primaryMuscleGroup,
    required this.secondaryMuscleGroups,
    required this.equipment,
    required this.exerciseType,
    required this.description,
  });

  final String id;
  final String name;
  final String slug;
  final String primaryMuscleGroup;
  final List<String> secondaryMuscleGroups;
  final String equipment;
  final String exerciseType;
  final String description;

  Iterable<String> get muscleGroups sync* {
    yield primaryMuscleGroup;
    yield* secondaryMuscleGroups;
  }
}
