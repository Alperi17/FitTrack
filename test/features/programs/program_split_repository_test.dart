import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/programs/data/repositories/supabase_program_repository.dart';
import 'package:fittrack/features/programs/data/services/program_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('template split türünü ve gerçek egzersiz hedeflerini eşler', () async {
    final repository = SupabaseProgramRepository(_DataSource());

    final result = await repository.loadCatalog();

    expect(result, isA<Success>());
    final program = (result as Success).data.single;
    expect(program.splitType, 'upper_lower');
    expect(program.splitLabel, 'Upper / Lower');
    expect(program.days.single.exercises.single.name, 'Bench Press');
    expect(program.days.single.exercises.single.targetLabel, '3 x 8-10');
  });
}

class _DataSource implements ProgramDataSource {
  @override
  Future<void> addExercise(String dayId, Map<String, dynamic> payload) =>
      throw UnimplementedError();

  @override
  Future<void> updateExercise(String id, Map<String, dynamic> payload) =>
      throw UnimplementedError();

  @override
  Future<void> deleteExercise(String id) => throw UnimplementedError();

  @override
  Future<String> joinProgram(String templateId) async => 'user-program';

  @override
  Future<Map<String, dynamic>?> loadActiveProgram() async => null;

  @override
  Future<ProgramCatalogRawData> loadCatalog() async =>
      ProgramCatalogRawData(templates: [_template()], userTargets: null);

  @override
  Future<Map<String, dynamic>> loadTemplate(String templateId) async =>
      _template();
}

Map<String, dynamic> _template() => {
  'id': 'template-id',
  'title': 'Upper Lower Başlangıç',
  'description': 'Dört günlük program',
  'goal': 'general_fitness',
  'level': 'beginner',
  'days_per_week': 4,
  'split_type': 'upper_lower',
  'equipment_requirements': ['Barbell'],
  'program_template_days': [
    {
      'id': 'day-id',
      'day_number': 1,
      'title': 'Gün 1 - Upper',
      'description': 'Üst vücut',
      'program_template_exercises': [
        {
          'id': 'relation-id',
          'sort_order': 1,
          'target_sets': 3,
          'target_reps_min': 8,
          'target_reps_max': 10,
          'target_duration_seconds': null,
          'target_distance_km': null,
          'rest_seconds': 90,
          'exercise': {
            'id': 'bench-id',
            'name': 'Bench Press',
            'primary_muscle_group': 'Göğüs',
            'equipment': 'Barbell',
            'exercise_type': 'strength',
          },
        },
      ],
    },
  ],
};
