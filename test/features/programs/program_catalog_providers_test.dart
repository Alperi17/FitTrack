import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:fittrack/features/programs/domain/repositories/program_repository.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('catalog provider filtre ve debounce durumunu yayınlar', () async {
    final repository = _Repository(const Success([_upperLower, _ppl]));
    final container = ProviderContainer(
      overrides: [programRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      programCatalogFilterProvider,
      (_, _) {},
    );
    addTearDown(subscription.close);

    expect(await container.read(programCatalogProvider.future), hasLength(2));
    container.read(programCatalogFilterProvider.notifier).selectDaysPerWeek(4);
    expect(
      container.read(filteredProgramCatalogProvider).requireValue.single.title,
      'Upper Lower Başlangıç',
    );

    container.read(programCatalogFilterProvider.notifier).search('ppl');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(
      container.read(filteredProgramCatalogProvider).requireValue,
      isEmpty,
    );

    container.read(programCatalogFilterProvider.notifier).clear();
    expect(
      container.read(filteredProgramCatalogProvider).requireValue,
      hasLength(2),
    );

    container.read(programCatalogFilterProvider.notifier).selectDaysPerWeek(4);
    container.read(programCatalogFilterProvider.notifier).search('ppl');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    container.read(programCatalogFilterProvider.notifier).clearSearch();
    expect(container.read(programCatalogFilterProvider).searchQuery, isEmpty);
    expect(container.read(programCatalogFilterProvider).daysPerWeek, 4);
    expect(repository.catalogLoads, 1);
  });
}

class _Repository implements ProgramRepository {
  _Repository(this.catalog);

  final Result<List<TrainingProgram>> catalog;
  int catalogLoads = 0;

  @override
  Future<Result<void>> addExercise(String dayId, ProgramExerciseInput input) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> updateExercise(String id, ProgramExerciseInput input) =>
      throw UnimplementedError();

  @override
  Future<Result<void>> deleteExercise(String id) => throw UnimplementedError();

  @override
  Future<Result<String>> joinProgram(String templateId) async =>
      const Success('user-program');

  @override
  Future<Result<TrainingProgram?>> loadActiveProgram() async =>
      const Success(null);

  @override
  Future<Result<List<TrainingProgram>>> loadCatalog() async {
    catalogLoads++;
    return catalog;
  }

  @override
  Future<Result<TrainingProgram>> loadTemplate(String templateId) async =>
      const Success(_upperLower);
}

const _upperLower = TrainingProgram(
  id: 'upper-lower',
  title: 'Upper Lower Başlangıç',
  description: 'Dört günlük program',
  goal: 'general_fitness',
  level: 'beginner',
  daysPerWeek: 4,
  splitType: 'upper_lower',
  equipment: ['Dumbbell'],
  days: [],
);

const _ppl = TrainingProgram(
  id: 'ppl',
  title: 'Push Pull Legs',
  description: 'Altı günlük program',
  goal: 'muscle_gain',
  level: 'advanced',
  daysPerWeek: 6,
  splitType: 'push_pull_legs',
  equipment: ['Barbell'],
  days: [],
);
