import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/onboarding/data/repositories/supabase_onboarding_repository.dart';
import 'package:fittrack/features/onboarding/data/services/onboarding_service.dart';
import 'package:fittrack/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final onboardingServiceProvider = Provider<OnboardingService>((ref) {
  return OnboardingService(ref.watch(supabaseClientProvider));
});

final onboardingRepositoryProvider = Provider<OnboardingRepository>((ref) {
  return SupabaseOnboardingRepository(ref.watch(onboardingServiceProvider));
});

final onboardingCompletedProvider = FutureProvider<bool>((ref) async {
  final result = await ref.watch(onboardingRepositoryProvider).isCompleted();
  return switch (result) {
    Success<bool>(:final data) => data,
    Failure<bool>(:final error) => throw error,
  };
});
