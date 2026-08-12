import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_filter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final exercises = [
    _exercise(
      name: 'Incline Dumbbell Press',
      primary: 'Göğüs',
      secondary: const ['Omuz', 'Arka Kol'],
      equipment: 'Dumbbell',
    ),
    _exercise(
      name: 'Barbell Row',
      primary: 'Sırt',
      secondary: const ['Ön Kol', 'Arka Omuz'],
      equipment: 'Barbell',
    ),
    _exercise(
      name: 'Bodyweight Squat',
      primary: 'Bacak',
      secondary: const ['Kalça'],
      equipment: 'Vücut Ağırlığı',
    ),
    _exercise(
      name: 'Triceps Pushdown',
      primary: 'Arka Kol',
      equipment: 'Kablo',
    ),
  ];

  for (final query in ['göğüs', 'GOGUS', 'sırt', 'SIRT', 'omuz', 'bacak']) {
    test('Türkçe arama "$query" için sonuç bulur', () {
      expect(
        filterExercises(exercises, ExerciseFilter(searchQuery: query)),
        isNotEmpty,
      );
    });
  }

  test('ön kol ve arka kol ikincil kas gruplarında aranabilir', () {
    expect(
      filterExercises(
        exercises,
        const ExerciseFilter(searchQuery: 'ön kol'),
      ).single.name,
      'Barbell Row',
    );
    expect(
      filterExercises(
        exercises,
        const ExerciseFilter(searchQuery: 'arka kol'),
      ).map((item) => item.name),
      containsAll(['Incline Dumbbell Press', 'Triceps Pushdown']),
    );
  });

  test('arama kas ekipman ve tür filtrelerini AND mantığıyla birleştirir', () {
    final result = filterExercises(
      exercises,
      const ExerciseFilter(
        searchQuery: 'press',
        muscleGroup: 'Göğüs',
        equipment: 'Dumbbell',
        exerciseType: 'strength',
      ),
    );

    expect(result.map((item) => item.name), ['Incline Dumbbell Press']);
  });

  test('secondary muscle group kas filtresine dahildir', () {
    final result = filterExercises(
      exercises,
      const ExerciseFilter(muscleGroup: 'Omuz'),
    );

    expect(result.single.name, 'Incline Dumbbell Press');
  });
}

ExerciseCatalogItem _exercise({
  required String name,
  required String primary,
  required String equipment,
  List<String> secondary = const [],
  String type = 'strength',
}) {
  return ExerciseCatalogItem(
    id: name,
    name: name,
    slug: name.toLowerCase().replaceAll(' ', '-'),
    primaryMuscleGroup: primary,
    secondaryMuscleGroups: secondary,
    equipment: equipment,
    exerciseType: type,
    description: 'Açıklama',
  );
}
