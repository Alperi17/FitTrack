import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/ai_coach/data/repositories/local_ai_coach_repository.dart';
import 'package:fittrack/features/ai_coach/data/services/ai_context_builder.dart';
import 'package:fittrack/features/ai_coach/data/services/supabase_ai_coach_service.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:fittrack/features/ai_coach/domain/repositories/ai_coach_repository.dart';
import 'package:fittrack/features/ai_coach/domain/services/ai_coach_service.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/nutrition/presentation/providers/nutrition_providers.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final aiContextBuilderProvider = Provider<AiContextBuilder>((ref) {
  return AiContextBuilder(
    ref.watch(nutritionRepositoryProvider),
    ref.watch(programRepositoryProvider),
    ref.watch(progressRepositoryProvider),
    ref.watch(workoutRepositoryProvider),
  );
});

final aiCoachRepositoryProvider = Provider<AiCoachRepository>((ref) {
  return LocalAiCoachRepository(
    ref.watch(aiContextBuilderProvider),
    ref.watch(aiCoachServiceProvider),
  );
});

final aiCoachFunctionClientProvider = Provider<AiCoachFunctionClient>((ref) {
  return SupabaseAiCoachFunctionClient(ref.watch(supabaseClientProvider));
});

final aiCoachServiceProvider = Provider<AiCoachService>((ref) {
  return SupabaseAiCoachService(ref.watch(aiCoachFunctionClientProvider));
});

final aiCoachContextProvider = FutureProvider.autoDispose
    .family<AiCoachContext, AiCoachContextRequest>((ref, request) async {
      final result = await ref
          .watch(aiCoachRepositoryProvider)
          .buildContext(request);
      return switch (result) {
        Success<AiCoachContext>(:final data) => data,
        Failure<AiCoachContext>(:final error) => throw error,
      };
    }, retry: (_, _) => null);
