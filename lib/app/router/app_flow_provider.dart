import 'package:fittrack/core/config/app_environment.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:fittrack/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppDestination { loading, authentication, onboarding, home, error }

class AppFlowState {
  const AppFlowState(this.destination, {this.error});

  final AppDestination destination;
  final Object? error;
}

final appFlowProvider = Provider<AppFlowState>((ref) {
  final environment = ref.watch(appEnvironmentProvider);
  if (!environment.isSupabaseConfigured) {
    return const AppFlowState(
      AppDestination.error,
      error: 'Supabase configuration is missing.',
    );
  }

  final authState = ref.watch(authStateProvider);
  return authState.when(
    loading: () => const AppFlowState(AppDestination.loading),
    error: (error, stackTrace) =>
        AppFlowState(AppDestination.error, error: error),
    data: (user) {
      if (user == null) {
        return const AppFlowState(AppDestination.authentication);
      }

      final onboarding = ref.watch(onboardingCompletedProvider);
      return onboarding.when(
        loading: () => const AppFlowState(AppDestination.loading),
        error: (error, stackTrace) =>
            AppFlowState(AppDestination.error, error: error),
        data: (isCompleted) => AppFlowState(
          isCompleted ? AppDestination.home : AppDestination.onboarding,
        ),
      );
    },
  );
});
