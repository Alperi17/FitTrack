import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/exercises/data/repositories/supabase_exercise_repository.dart';
import 'package:fittrack/features/exercises/data/services/exercise_service.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_detail.dart';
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

  test('exercise detail metadata ve boş media listesini map eder', () async {
    final repository = SupabaseExerciseRepository(
      _FakeExerciseDataSource(const [], detail: _detailRaw()),
    );

    final result = await repository.loadExerciseDetail('exercise-id');

    expect(result, isA<Success<ExerciseDetail?>>());
    final detail = (result as Success<ExerciseDetail?>).data!;
    expect(detail.id, 'exercise-id');
    expect(detail.difficulty, 'intermediate');
    expect(detail.instructions, ['Hazırlan.', 'İt.', 'Kontrollü dön.']);
    expect(detail.primaryMuscleGroup, 'Göğüs');
    expect(detail.secondaryMuscleGroups, ['Omuz', 'Triceps']);
    expect(detail.media, isEmpty);
  });

  test('aktif media kayıtlarını sortOrder ve id ile sıralar', () async {
    final repository = SupabaseExerciseRepository(
      _FakeExerciseDataSource(
        const [],
        detail: _detailRaw(
          media: [
            _mediaRaw(id: 'media-c', sortOrder: 2),
            _mediaRaw(id: 'media-b', sortOrder: 1),
            _mediaRaw(id: 'media-a', sortOrder: 1),
            _mediaRaw(id: 'inactive', sortOrder: 0, isActive: false),
          ],
        ),
      ),
    );

    final result = await repository.loadExerciseDetail('exercise-id');
    final detail = (result as Success<ExerciseDetail?>).data!;

    expect(detail.media.map((item) => item.id), [
      'media-a',
      'media-b',
      'media-c',
    ]);
    expect(detail.media.map((item) => item.sortOrder), [1, 1, 2]);
    expect(detail.media.first.mediaType, 'gif');
    expect(detail.media.first.storagePath, 'exercises/media-a.gif');
    expect(detail.media.first.url, 'https://cdn.example.com/media-a.gif');
  });

  test('exercise bulunamadığında başarılı null sonucu döndürür', () async {
    final repository = SupabaseExerciseRepository(
      const _FakeExerciseDataSource([]),
    );

    final result = await repository.loadExerciseDetail('missing-id');

    expect(result, isA<Success<ExerciseDetail?>>());
    expect((result as Success<ExerciseDetail?>).data, isNull);
  });

  test('detail data source hatasını Failure olarak döndürür', () async {
    final repository = SupabaseExerciseRepository(_ThrowingDataSource());

    final result = await repository.loadExerciseDetail('exercise-id');

    expect(result, isA<Failure<ExerciseDetail?>>());
  });

  test('nullable difficulty ve instructions alanlarında crash olmaz', () async {
    final repository = SupabaseExerciseRepository(
      _FakeExerciseDataSource(
        const [],
        detail: _detailRaw(difficulty: null, instructions: null),
      ),
    );

    final result = await repository.loadExerciseDetail('exercise-id');
    final detail = (result as Success<ExerciseDetail?>).data!;

    expect(detail.difficulty, isNull);
    expect(detail.instructions, isNull);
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
  const _FakeExerciseDataSource(this.rows, {this.detail});

  final List<Map<String, dynamic>> rows;
  final ExerciseDetailData? detail;

  @override
  Future<List<Map<String, dynamic>>> loadActiveExercises() async => rows;

  @override
  Future<ExerciseDetailData?> loadExerciseDetail(String exerciseId) async =>
      detail;
}

class _ThrowingDataSource implements ExerciseDataSource {
  @override
  Future<List<Map<String, dynamic>>> loadActiveExercises() {
    throw Exception('network');
  }

  @override
  Future<ExerciseDetailData?> loadExerciseDetail(String exerciseId) {
    throw Exception('database');
  }
}

ExerciseDetailData _detailRaw({
  String? difficulty = 'intermediate',
  List<String>? instructions = const ['Hazırlan.', 'İt.', 'Kontrollü dön.'],
  List<Map<String, dynamic>> media = const [],
}) {
  return (
    exercise: {
      'id': 'exercise-id',
      'name': 'Incline Dumbbell Press',
      'slug': 'incline-dumbbell-press',
      'primary_muscle_group': 'Göğüs',
      'secondary_muscle_groups': ['Omuz', 'Triceps'],
      'equipment': 'Dumbbell',
      'exercise_type': 'strength',
      'description': 'Kontrollü press.',
      'difficulty': difficulty,
      'instructions': instructions,
      'is_active': true,
    },
    media: media,
  );
}

Map<String, dynamic> _mediaRaw({
  required String id,
  required int sortOrder,
  bool isActive = true,
}) {
  return {
    'id': id,
    'exercise_id': 'exercise-id',
    'media_type': 'gif',
    'storage_path': 'exercises/$id.gif',
    'public_url': 'https://cdn.example.com/$id.gif',
    'thumbnail_path': null,
    'sort_order': sortOrder,
    'is_active': isActive,
  };
}
