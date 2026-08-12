import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/exercises/data/repositories/supabase_exercise_repository.dart';
import 'package:fittrack/features/exercises/data/services/exercise_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'aktif egzersizleri map eder ve pasif kaydı savunmacı olarak eler',
    () async {
      final repository = SupabaseExerciseRepository(
        _FakeExerciseDataSource([
          _exerciseRaw(),
          _exerciseRaw(id: 'inactive-id', isActive: false),
        ]),
      );

      final result = await repository.loadActiveExercises();

      expect(result, isA<Success>());
      final exercises = (result as Success).data as List;
      expect(exercises, hasLength(1));
      expect(exercises.single.name, 'Incline Dumbbell Press');
      expect(exercises.single.secondaryMuscleGroups, ['Omuz', 'Arka Kol']);
    },
  );

  test('data source hatasını Failure olarak döndürür', () async {
    final repository = SupabaseExerciseRepository(_ThrowingDataSource());

    final result = await repository.loadActiveExercises();

    expect(result, isA<Failure>());
  });
}

Map<String, dynamic> _exerciseRaw({
  String id = 'exercise-id',
  bool isActive = true,
}) {
  return {
    'id': id,
    'name': 'Incline Dumbbell Press',
    'slug': 'incline-dumbbell-press',
    'primary_muscle_group': 'Göğüs',
    'secondary_muscle_groups': ['Omuz', 'Arka Kol'],
    'equipment': 'Dumbbell',
    'exercise_type': 'strength',
    'description': 'Kontrollü press.',
    'is_active': isActive,
  };
}

class _FakeExerciseDataSource implements ExerciseDataSource {
  const _FakeExerciseDataSource(this.rows);

  final List<Map<String, dynamic>> rows;

  @override
  Future<List<Map<String, dynamic>>> loadActiveExercises() async => rows;
}

class _ThrowingDataSource implements ExerciseDataSource {
  @override
  Future<List<Map<String, dynamic>>> loadActiveExercises() {
    throw Exception('network');
  }
}
