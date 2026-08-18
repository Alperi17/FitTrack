import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProgressController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> addWeight(AddWeightInput input) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref.read(progressRepositoryProvider).addWeight(input);
    return switch (result) {
      Success<void>() => _weightAdded(),
      Failure<void>(:final error) => _fail(error),
    };
  }

  Future<bool> addBodyMeasurement(AddBodyMeasurementInput input) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(progressRepositoryProvider)
        .addBodyMeasurement(input);
    return switch (result) {
      Success<void>() => _bodyMeasurementAdded(),
      Failure<void>(:final error) => _fail(error),
    };
  }

  bool _weightAdded() {
    state = const AsyncData(null);
    ref.invalidate(progressSummaryProvider);
    ref.invalidate(dashboardSummaryProvider);
    return true;
  }

  bool _bodyMeasurementAdded() {
    state = const AsyncData(null);
    ref.invalidate(bodyMeasurementsProvider);
    ref.invalidate(gamificationSummaryProvider);
    return true;
  }

  bool _fail(Object error) {
    state = AsyncError(error, StackTrace.current);
    return false;
  }
}

final progressControllerProvider =
    AsyncNotifierProvider<ProgressController, void>(ProgressController.new);
