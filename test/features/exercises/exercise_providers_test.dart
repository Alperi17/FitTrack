import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_detail.dart';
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

  test(
    'detail family provider exercise id aktarır ve sonucu cacheler',
    () async {
      final repository = _Repository(
        const Success([_bench, _row]),
        detailResult: const Success(_detail),
      );
      final container = ProviderContainer(
        overrides: [exerciseRepositoryProvider.overrideWithValue(repository)],
      );
      addTearDown(container.dispose);

      final first = container.read(
        exerciseDetailProvider('exercise-id').future,
      );
      final second = container.read(
        exerciseDetailProvider('exercise-id').future,
      );

      expect(await first, same(_detail));
      expect(await second, same(_detail));
      expect(repository.detailIds, ['exercise-id']);
    },
  );
}

class _Repository implements ExerciseRepository {
  _Repository(
    this.result, {
    this.detailResult = const Success<ExerciseDetail?>(null),
  });

  final Result<List<ExerciseCatalogItem>> result;
  final Result<ExerciseDetail?> detailResult;
  int loadCalls = 0;
  final List<String> detailIds = [];

  @override
  Future<Result<List<ExerciseCatalogItem>>> loadActiveExercises() async {
    loadCalls++;
    return result;
  }

  @override
  Future<Result<ExerciseDetail?>> loadExerciseDetail(String exerciseId) async {
    detailIds.add(exerciseId);
    return detailResult;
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

const _detail = ExerciseDetail(
  id: 'exercise-id',
  name: 'Bench Press',
  slug: 'bench-press',
  primaryMuscleGroup: 'Göğüs',
  secondaryMuscleGroups: ['Omuz', 'Triceps'],
  equipment: 'Barbell',
  exerciseType: 'strength',
  description: 'Press',
  difficulty: 'intermediate',
  instructions: ['Hazırlan.', 'İt.', 'Kontrollü dön.'],
  isActive: true,
  media: [],
);
