import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/domain/repositories/exercise_repository.dart';
import 'package:fittrack/features/exercises/presentation/providers/exercise_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('catalog provider success ve filtre state akışını üretir', () async {
    final repository = _Repository(const Success([_bench, _row]));
    final container = ProviderContainer(
      overrides: [exerciseRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(exerciseFilterProvider, (_, _) {});
    addTearDown(subscription.close);

    expect(await container.read(exerciseCatalogProvider.future), hasLength(2));
    container.read(exerciseFilterProvider.notifier).selectEquipment('Dumbbell');
    expect(container.read(exerciseFilterProvider).equipment, 'Dumbbell');
    expect(
      container.read(filteredExercisesProvider).requireValue.single.name,
      'Bench Press',
    );

    container.read(exerciseFilterProvider.notifier).search('row');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    expect(container.read(filteredExercisesProvider).requireValue, isEmpty);

    container.read(exerciseFilterProvider.notifier).clear();
    expect(
      container.read(filteredExercisesProvider).requireValue,
      hasLength(2),
    );

    container.read(exerciseFilterProvider.notifier).selectEquipment('Barbell');
    container.read(exerciseFilterProvider.notifier).search('bench');
    await Future<void>.delayed(const Duration(milliseconds: 400));
    container.read(exerciseFilterProvider.notifier).clearSearch();
    expect(container.read(exerciseFilterProvider).searchQuery, isEmpty);
    expect(container.read(exerciseFilterProvider).equipment, 'Barbell');
    expect(repository.loadCalls, 1);
  });
}

class _Repository implements ExerciseRepository {
  _Repository(this.result);

  final Result<List<ExerciseCatalogItem>> result;
  int loadCalls = 0;

  @override
  Future<Result<List<ExerciseCatalogItem>>> loadActiveExercises() async {
    loadCalls++;
    return result;
  }
}

const _bench = ExerciseCatalogItem(
  id: 'bench',
  name: 'Bench Press',
  slug: 'bench-press',
  primaryMuscleGroup: 'Göğüs',
  secondaryMuscleGroups: ['Omuz'],
  equipment: 'Dumbbell',
  exerciseType: 'strength',
  description: 'Press',
);

const _row = ExerciseCatalogItem(
  id: 'row',
  name: 'Barbell Row',
  slug: 'barbell-row',
  primaryMuscleGroup: 'Sırt',
  secondaryMuscleGroups: ['Ön Kol'],
  equipment: 'Barbell',
  exerciseType: 'strength',
  description: 'Row',
);
