import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/programs/data/repositories/supabase_program_repository.dart';
import 'package:fittrack/features/programs/data/services/program_service.dart';
import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('katalogu esler ve hedefe uygun programi onerir', () async {
    final service = _FakeProgramDataSource(
      catalog: ProgramCatalogRawData(
        templates: [_templateRaw()],
        userTargets: {'main_goal': 'weight_loss', 'training_level': 'beginner'},
      ),
    );
    final repository = SupabaseProgramRepository(service);

    final result = await repository.loadCatalog();

    expect(result, isA<Success>());
    final programs = (result as Success).data as List;
    expect(programs, hasLength(1));
    expect(programs.single.isRecommended, isTrue);
    expect(programs.single.days.single.exercises.single.name, 'Goblet Squat');
    expect(programs.single.days.single.exercises.single.targetSets, 3);
    expect(programs.single.days.single.exercises.single.targetRepsMin, 10);
    expect(programs.single.days.single.exercises.single.targetRepsMax, 12);
    expect(programs.single.exerciseCount, 1);
  });

  test('programa katilma sonucunu repository uzerinden tasir', () async {
    final service = _FakeProgramDataSource(
      catalog: const ProgramCatalogRawData(templates: [], userTargets: null),
    );
    final repository = SupabaseProgramRepository(service);

    final result = await repository.joinProgram('template-id');

    expect(result, isA<Success<String>>());
    expect((result as Success<String>).data, 'user-program-id');
    expect(service.joinedTemplateId, 'template-id');
  });

  test('uzak seed verisindeki eski UTF-8 kodlamasini duzeltir', () async {
    final template = _templateRaw()
      ..['title'] =
          'Ya\u00c4\u0178 Kayb\u00c4\u00b1 Ba\u00c5\u0178lang\u00c4\u00b1\u00c3\u00a7'
      ..['description'] =
          'Ba\u00c5\u0178lang\u00c4\u00b1\u00c3\u00a7 program\u00c4\u00b1'
      ..['equipment_requirements'] = ['Ko\u00c5\u0178u Band\u00c4\u00b1'];
    final service = _FakeProgramDataSource(
      catalog: ProgramCatalogRawData(templates: [template], userTargets: null),
    );
    final repository = SupabaseProgramRepository(service);

    final result = await repository.loadCatalog();

    final program = (result as Success<List>).data.single;
    expect(program.title, 'Yağ Kaybı Başlangıç');
    expect(program.description, 'Başlangıç programı');
    expect(program.equipment, ['Koşu Bandı']);
  });

  test('strength egzersizini dogru payload ile sona ekler', () async {
    final service = _FakeProgramDataSource(
      catalog: const ProgramCatalogRawData(templates: [], userTargets: null),
    );
    final repository = SupabaseProgramRepository(service);

    final result = await repository.addExercise(
      'day-id',
      const ProgramExerciseInput(
        exerciseId: 'bench-id',
        exerciseType: 'strength',
        targetSets: 4,
        targetRepsMin: 6,
        targetRepsMax: 8,
        targetDurationSeconds: 30,
        targetDistanceKm: 1,
        restSeconds: 120,
      ),
    );

    expect(result, isA<Success<void>>());
    expect(service.addedDayId, 'day-id');
    expect(service.addedPayload, {
      'exercise_id': 'bench-id',
      'target_sets': 4,
      'target_reps_min': 6,
      'target_reps_max': 8,
      'target_duration_seconds': null,
      'target_distance_km': null,
      'rest_seconds': 120,
    });
  });

  test('cardio hedeflerini update payloadina esler', () async {
    final service = _FakeProgramDataSource(
      catalog: const ProgramCatalogRawData(templates: [], userTargets: null),
    );
    final repository = SupabaseProgramRepository(service);

    final result = await repository.updateExercise(
      'program-exercise-id',
      const ProgramExerciseInput(
        exerciseId: 'run-id',
        exerciseType: 'cardio',
        targetSets: 1,
        targetRepsMin: 10,
        targetRepsMax: 12,
        targetDurationSeconds: 900,
        targetDistanceKm: 3.5,
        restSeconds: 30,
      ),
    );

    expect(result, isA<Success<void>>());
    expect(service.updatedExerciseId, 'program-exercise-id');
    expect(service.updatedPayload?['target_reps_min'], isNull);
    expect(service.updatedPayload?['target_duration_seconds'], 900);
    expect(service.updatedPayload?['target_distance_km'], 3.5);
  });

  test('gecersiz input data sourcea gonderilmez', () async {
    final service = _FakeProgramDataSource(
      catalog: const ProgramCatalogRawData(templates: [], userTargets: null),
    );
    final repository = SupabaseProgramRepository(service);

    final result = await repository.addExercise(
      'day-id',
      const ProgramExerciseInput(
        exerciseId: 'bench-id',
        exerciseType: 'strength',
        targetSets: 0,
        targetRepsMin: 12,
        targetRepsMax: 8,
        restSeconds: 60,
      ),
    );

    expect(result, isA<Failure<void>>());
    expect(service.addedPayload, isNull);
  });

  test('egzersiz silme islemini data sourcea tasir', () async {
    final service = _FakeProgramDataSource(
      catalog: const ProgramCatalogRawData(templates: [], userTargets: null),
    );
    final repository = SupabaseProgramRepository(service);

    final result = await repository.deleteExercise('program-exercise-id');

    expect(result, isA<Success<void>>());
    expect(service.deletedExerciseId, 'program-exercise-id');
  });
}

Map<String, dynamic> _templateRaw() {
  return {
    'id': 'template-id',
    'title': 'Yağ Kaybı Başlangıç',
    'description': 'Başlangıç programı',
    'goal': 'weight_loss',
    'level': 'beginner',
    'days_per_week': 3,
    'equipment_requirements': ['Dumbbell'],
    'program_template_days': [
      {
        'id': 'day-id',
        'day_number': 1,
        'title': 'Gün 1',
        'description': 'Tüm vücut',
        'program_template_exercises': [
          {
            'id': 'relation-id',
            'sort_order': 1,
            'target_sets': 3,
            'target_reps_min': 10,
            'target_reps_max': 12,
            'target_duration_seconds': null,
            'target_distance_km': null,
            'rest_seconds': 60,
            'exercise': {
              'id': 'exercise-id',
              'name': 'Goblet Squat',
              'primary_muscle_group': 'Quadriceps',
              'equipment': 'Dumbbell',
              'exercise_type': 'strength',
            },
          },
        ],
      },
    ],
  };
}

class _FakeProgramDataSource implements ProgramDataSource {
  _FakeProgramDataSource({required this.catalog});

  final ProgramCatalogRawData catalog;
  String? joinedTemplateId;
  String? addedDayId;
  Map<String, dynamic>? addedPayload;
  String? updatedExerciseId;
  Map<String, dynamic>? updatedPayload;
  String? deletedExerciseId;

  @override
  Future<void> addExercise(String dayId, Map<String, dynamic> payload) async {
    addedDayId = dayId;
    addedPayload = payload;
  }

  @override
  Future<void> updateExercise(String id, Map<String, dynamic> payload) async {
    updatedExerciseId = id;
    updatedPayload = payload;
  }

  @override
  Future<void> deleteExercise(String id) async {
    deletedExerciseId = id;
  }

  @override
  Future<String> joinProgram(String templateId) async {
    joinedTemplateId = templateId;
    return 'user-program-id';
  }

  @override
  Future<Map<String, dynamic>?> loadActiveProgram() async => null;

  @override
  Future<ProgramCatalogRawData> loadCatalog() async => catalog;

  @override
  Future<Map<String, dynamic>> loadTemplate(String templateId) async {
    return _templateRaw();
  }
}
