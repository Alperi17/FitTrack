import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/gamification/data/repositories/supabase_gamification_repository.dart';
import 'package:fittrack/features/gamification/data/services/gamification_service.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:fittrack/features/gamification/domain/repositories/gamification_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final gamificationServiceProvider = Provider<GamificationDataSource>((ref) {
  return GamificationService(ref.watch(supabaseClientProvider));
});

final gamificationRepositoryProvider = Provider<GamificationRepository>((ref) {
  return SupabaseGamificationRepository(ref.watch(gamificationServiceProvider));
});

final gamificationSummaryProvider = FutureProvider<GamificationSummary>((
  ref,
) async {
  final result = await ref
      .watch(gamificationRepositoryProvider)
      .loadGamification();
  return switch (result) {
    Success<GamificationSummary>(:final data) => data,
    Failure<GamificationSummary>(:final error) => throw error,
  };
});
