import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';

class ExerciseFilter {
  const ExerciseFilter({
    this.searchQuery = '',
    this.muscleGroup,
    this.equipment,
    this.exerciseType,
  });

  final String searchQuery;
  final String? muscleGroup;
  final String? equipment;
  final String? exerciseType;

  bool get hasFilters =>
      searchQuery.trim().isNotEmpty ||
      muscleGroup != null ||
      equipment != null ||
      exerciseType != null;

  ExerciseFilter copyWith({
    String? searchQuery,
    String? muscleGroup,
    String? equipment,
    String? exerciseType,
    bool clearMuscleGroup = false,
    bool clearEquipment = false,
    bool clearExerciseType = false,
  }) {
    return ExerciseFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      muscleGroup: clearMuscleGroup ? null : muscleGroup ?? this.muscleGroup,
      equipment: clearEquipment ? null : equipment ?? this.equipment,
      exerciseType: clearExerciseType
          ? null
          : exerciseType ?? this.exerciseType,
    );
  }
}

List<ExerciseCatalogItem> filterExercises(
  List<ExerciseCatalogItem> exercises,
  ExerciseFilter filter,
) {
  final query = normalizeTurkishSearch(filter.searchQuery.trim());
  return exercises
      .where((exercise) {
        final searchableText = normalizeTurkishSearch(
          [
            exercise.name,
            exercise.primaryMuscleGroup,
            ...exercise.secondaryMuscleGroups,
            exercise.equipment,
          ].join(' '),
        );
        final matchesSearch = query.isEmpty || searchableText.contains(query);
        final matchesMuscle =
            filter.muscleGroup == null ||
            exercise.muscleGroups.contains(filter.muscleGroup);
        final matchesEquipment =
            filter.equipment == null || exercise.equipment == filter.equipment;
        final matchesType =
            filter.exerciseType == null ||
            exercise.exerciseType == filter.exerciseType;
        return matchesSearch &&
            matchesMuscle &&
            matchesEquipment &&
            matchesType;
      })
      .toList(growable: false);
}

String normalizeTurkishSearch(String value) {
  return value
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ı', 'i')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u');
}
