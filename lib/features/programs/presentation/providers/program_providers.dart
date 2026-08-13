import 'dart:async';

import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/programs/data/repositories/supabase_program_repository.dart';
import 'package:fittrack/features/programs/data/services/program_service.dart';
import 'package:fittrack/features/programs/domain/models/program_catalog_filter.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/domain/repositories/program_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final programServiceProvider = Provider<ProgramDataSource>((ref) {
  return ProgramService(ref.watch(supabaseClientProvider));
});

final programRepositoryProvider = Provider<ProgramRepository>((ref) {
  return SupabaseProgramRepository(ref.watch(programServiceProvider));
});

final programCatalogProvider = FutureProvider<List<TrainingProgram>>((
  ref,
) async {
  final result = await ref.watch(programRepositoryProvider).loadCatalog();
  return switch (result) {
    Success<List<TrainingProgram>>(:final data) => data,
    Failure<List<TrainingProgram>>(:final error) => throw error,
  };
});

class ProgramCatalogFilterController extends Notifier<ProgramCatalogFilter> {
  Timer? _debounce;

  @override
  ProgramCatalogFilter build() {
    ref.onDispose(() => _debounce?.cancel());
    return const ProgramCatalogFilter();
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

  void selectDaysPerWeek(int? value) {
    state = state.copyWith(daysPerWeek: value, clearDaysPerWeek: value == null);
  }

  void selectSplitType(String? value) {
    state = state.copyWith(splitType: value, clearSplitType: value == null);
  }

  void clear() {
    _debounce?.cancel();
    state = const ProgramCatalogFilter();
  }
}

final programCatalogFilterProvider =
    NotifierProvider.autoDispose<
      ProgramCatalogFilterController,
      ProgramCatalogFilter
    >(ProgramCatalogFilterController.new);

final filteredProgramCatalogProvider =
    Provider.autoDispose<AsyncValue<List<TrainingProgram>>>((ref) {
      final catalog = ref.watch(programCatalogProvider);
      final filter = ref.watch(programCatalogFilterProvider);
      return catalog.whenData((programs) => filterPrograms(programs, filter));
    });

final programDetailProvider = FutureProvider.family<TrainingProgram, String>((
  ref,
  templateId,
) async {
  final result = await ref
      .watch(programRepositoryProvider)
      .loadTemplate(templateId);
  return switch (result) {
    Success<TrainingProgram>(:final data) => data,
    Failure<TrainingProgram>(:final error) => throw error,
  };
});

final activeProgramProvider = FutureProvider<TrainingProgram?>((ref) async {
  final result = await ref.watch(programRepositoryProvider).loadActiveProgram();
  return switch (result) {
    Success<TrainingProgram?>(:final data) => data,
    Failure<TrainingProgram?>(:final error) => throw error,
  };
});
