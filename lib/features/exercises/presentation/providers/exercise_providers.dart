import 'dart:async';

import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/exercises/data/repositories/supabase_exercise_repository.dart';
import 'package:fittrack/features/exercises/data/services/exercise_service.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_catalog_item.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_detail.dart';
import 'package:fittrack/features/exercises/domain/models/exercise_filter.dart';
import 'package:fittrack/features/exercises/domain/repositories/exercise_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final exerciseServiceProvider = Provider<ExerciseDataSource>((ref) {
  return ExerciseService(ref.watch(supabaseClientProvider));
});

final exerciseRepositoryProvider = Provider<ExerciseRepository>((ref) {
  return SupabaseExerciseRepository(ref.watch(exerciseServiceProvider));
});

final exerciseCatalogProvider = FutureProvider<List<ExerciseCatalogItem>>((
  ref,
) async {
  final result = await ref
      .watch(exerciseRepositoryProvider)
      .loadActiveExercises();
  return switch (result) {
    Success<List<ExerciseCatalogItem>>(:final data) => data,
    Failure<List<ExerciseCatalogItem>>(:final error) => throw error,
  };
});

final exerciseDetailProvider = FutureProvider.family<ExerciseDetail?, String>((
  ref,
  exerciseId,
) async {
  final result = await ref
      .watch(exerciseRepositoryProvider)
      .loadExerciseDetail(exerciseId);
  return switch (result) {
    Success<ExerciseDetail?>(:final data) => data,
    Failure<ExerciseDetail?>(:final error) => throw error,
  };
}, retry: (_, _) => null);

class ExerciseFilterController extends Notifier<ExerciseFilter> {
  Timer? _debounce;

  @override
  ExerciseFilter build() {
    ref.onDispose(() => _debounce?.cancel());
    return const ExerciseFilter();
  }

  void search(String value) {
    _debounce?.cancel();
    _debounce = Timer(
      const Duration(milliseconds: 350),
      () => state = state.copyWith(searchQuery: value),
    );
  }

  void clearSearch() {
    _debounce?.cancel();
    state = state.copyWith(searchQuery: '');
  }

  void selectMuscleGroup(String? value) {
    state = state.copyWith(muscleGroup: value, clearMuscleGroup: value == null);
  }

  void selectEquipment(String? value) {
    state = state.copyWith(equipment: value, clearEquipment: value == null);
  }

  void selectExerciseType(String? value) {
    state = state.copyWith(
      exerciseType: value,
      clearExerciseType: value == null,
    );
  }

  void clear() {
    _debounce?.cancel();
    state = const ExerciseFilter();
  }
}

final exerciseFilterProvider =
    NotifierProvider.autoDispose<ExerciseFilterController, ExerciseFilter>(
      ExerciseFilterController.new,
    );

final filteredExercisesProvider =
    Provider.autoDispose<AsyncValue<List<ExerciseCatalogItem>>>((ref) {
      final catalog = ref.watch(exerciseCatalogProvider);
      final filter = ref.watch(exerciseFilterProvider);
      return catalog.whenData((items) => filterExercises(items, filter));
    });
