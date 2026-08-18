import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class WaterController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> add(int amountMl) async {
    if (state.isLoading) return;
    state = const AsyncLoading();
    final result = await ref
        .read(dashboardRepositoryProvider)
        .addWater(amountMl);
    state = switch (result) {
      Success<void>() => const AsyncData(null),
      Failure<void>(:final error) => AsyncError(
        error,
        error.stackTrace ?? StackTrace.current,
      ),
    };
    if (result is Success<void>) {
      ref.invalidate(dashboardSummaryProvider);
      ref.invalidate(gamificationSummaryProvider);
    }
  }
}

final waterControllerProvider = AsyncNotifierProvider<WaterController, void>(
  WaterController.new,
);
