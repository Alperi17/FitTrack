import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/programs/data/repositories/supabase_program_repository.dart';
import 'package:fittrack/features/programs/data/services/program_service.dart';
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
