import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/onboarding/domain/models/onboarding_input.dart';
import 'package:fittrack/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OnboardingController extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<bool> complete(OnboardingInput input) async {
    if (state.isLoading) return false;
    state = const AsyncLoading();
    final result = await ref.read(onboardingRepositoryProvider).complete(input);
    return switch (result) {
      Success<void>() => _finishSuccessfully(),
      Failure<void>(:final error) => _finishWithError(error),
    };
  }

  bool _finishSuccessfully() {
    state = const AsyncData(null);
    ref.invalidate(onboardingCompletedProvider);
    return true;
  }

  bool _finishWithError(Object error) {
    state = AsyncError(error, StackTrace.current);
    return false;
  }
}

final onboardingControllerProvider =
    AsyncNotifierProvider<OnboardingController, void>(OnboardingController.new);
