import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/nutrition/presentation/providers/nutrition_providers.dart';
import 'package:fittrack/features/profile/domain/models/profile_models.dart';
import 'package:fittrack/features/profile/presentation/providers/profile_providers.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> updateBasicProfile(BasicProfileUpdate input) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(profileRepositoryProvider)
        .updateBasicProfile(input);
    return _finish(result, invalidateDashboard: true);
  }

  Future<bool> addWeightMeasurement(WeightMeasurementInput input) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(profileRepositoryProvider)
        .addWeightMeasurement(input);
    return _finish(result, invalidateDashboard: true, invalidateProgress: true);
  }

  Future<bool> updateTargets(ProfileTargetsUpdate input) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref
        .read(profileRepositoryProvider)
        .updateTargets(input);
    return _finish(
      result,
      invalidateDashboard: true,
      invalidateNutrition: true,
      invalidateProgress: true,
      invalidatePrograms: true,
    );
  }

  bool _finish(
    Result<void> result, {
    bool invalidateDashboard = false,
    bool invalidateNutrition = false,
    bool invalidateProgress = false,
    bool invalidatePrograms = false,
  }) {
    return switch (result) {
      Success<void>() => _success(
        invalidateDashboard: invalidateDashboard,
        invalidateNutrition: invalidateNutrition,
        invalidateProgress: invalidateProgress,
        invalidatePrograms: invalidatePrograms,
      ),
      Failure<void>(:final error) => _failure(error),
    };
  }

  bool _success({
    required bool invalidateDashboard,
    required bool invalidateNutrition,
    required bool invalidateProgress,
    required bool invalidatePrograms,
  }) {
    state = const AsyncData(null);
    ref.invalidate(profileSnapshotProvider);
    if (invalidateDashboard) ref.invalidate(dashboardSummaryProvider);
    if (invalidateNutrition) ref.invalidate(nutritionDayProvider);
    if (invalidateProgress) ref.invalidate(progressSummaryProvider);
    if (invalidatePrograms) ref.invalidate(programCatalogProvider);
    return true;
  }

  bool _failure(Object error) {
    state = AsyncError(error, StackTrace.current);
    return false;
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, void>(ProfileController.new);
