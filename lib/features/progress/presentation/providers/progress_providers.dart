import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/progress/data/repositories/supabase_progress_repository.dart';
import 'package:fittrack/features/progress/data/services/progress_service.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/domain/repositories/progress_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final progressServiceProvider = Provider<ProgressDataSource>((ref) {
  return ProgressService(ref.watch(supabaseClientProvider));
});

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return SupabaseProgressRepository(ref.watch(progressServiceProvider));
});

class ProgressRangeController extends Notifier<ProgressRange> {
  @override
  ProgressRange build() => ProgressRange.sevenDays;

  void select(ProgressRange range) => state = range;
}

final progressRangeProvider =
    NotifierProvider<ProgressRangeController, ProgressRange>(
      ProgressRangeController.new,
    );

final progressSummaryProvider = FutureProvider<ProgressSummary>((ref) async {
  final range = ref.watch(progressRangeProvider);
  final result = await ref
      .watch(progressRepositoryProvider)
      .loadProgress(range);
  return switch (result) {
    Success<ProgressSummary>(:final data) => data,
    Failure<ProgressSummary>(:final error) => throw error,
  };
});

typedef BodyMeasurementsQuery = ({
  BodyMeasurementType type,
  ProgressRange range,
});

final bodyMeasurementsProvider =
    FutureProvider.family<BodyMeasurementSeries, BodyMeasurementsQuery>((
      ref,
      query,
    ) async {
      final result = await ref
          .watch(progressRepositoryProvider)
          .loadBodyMeasurements(query.type, query.range);
      return switch (result) {
        Success<BodyMeasurementSeries>(:final data) => data,
        Failure<BodyMeasurementSeries>(:final error) => throw error,
      };
    });
