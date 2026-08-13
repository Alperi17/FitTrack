import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/ai_coach/data/services/ai_context_builder.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:fittrack/features/ai_coach/domain/repositories/ai_coach_repository.dart';
import 'package:fittrack/features/ai_coach/domain/services/ai_coach_service.dart';

class LocalAiCoachRepository extends RepositoryBase
    implements AiCoachRepository {
  const LocalAiCoachRepository(
    this._builder,
    this._service, [
    this._scopeResolver = const AiCoachContextScopeResolver(),
  ]);

  final AiContextBuilder _builder;
  final AiCoachService _service;
  final AiCoachContextScopeResolver _scopeResolver;

  @override
  Future<Result<AiCoachContext>> buildContext(AiCoachContextRequest request) =>
      guard(() => _builder.build(request));

  @override
  Future<Result<AiCoachReply>> answer(AiCoachQuestion question) async {
    final contextResult = await buildContext(
      _scopeResolver.resolve(question.message),
    );
    return switch (contextResult) {
      Success<AiCoachContext>(:final data) => _service.answer(
        AiCoachPrompt(
          question: question.message,
          context: data,
          history: question.history.take(8).toList(growable: false),
        ),
      ),
      Failure<AiCoachContext>(:final error) => Failure(error),
    };
  }
}

class AiCoachContextScopeResolver {
  const AiCoachContextScopeResolver();

  AiCoachContextRequest resolve(String question) {
    final normalized = _normalize(question);
    final exerciseQuery = _exerciseQuery(normalized);
    final isNutrition = _containsAny(normalized, const [
      'kalori',
      'protein',
      'karbonhidrat',
      'yag',
      'makro',
      'yemek',
      'beslen',
    ]);
    final isWorkout = _containsAny(normalized, const [
      'antrenman',
      'workout',
      'egzersiz',
      'set',
      'tekrar',
      'agirlik',
      'pulldown',
      'squat',
      'press',
      'row',
      'progressive',
      'pr',
    ]);
    final isProgress = _containsAny(normalized, const [
      'kilo',
      'hedef',
      'ilerleme',
      'progress',
    ]);

    if (isNutrition && !isWorkout) {
      return const AiCoachContextRequest(
        scopes: {
          AiContextScope.user,
          AiContextScope.nutrition,
          AiContextScope.progress,
        },
        maxRecentWorkouts: 0,
        maxExerciseSessions: 0,
        maxExercises: 0,
      );
    }
    if (isWorkout && !isNutrition) {
      if (exerciseQuery != null) {
        return AiCoachContextRequest.forExercise(exerciseQuery);
      }
      final needsWorkoutHistory = _containsAny(normalized, const [
        'gecen',
        'son antrenman',
        'ne yaptim',
        'performans',
        'progressive',
        'agirlik',
        'set',
        'tekrar',
        'pr',
      ]);
      if (!needsWorkoutHistory) {
        return const AiCoachContextRequest(
          scopes: {AiContextScope.user, AiContextScope.program},
          maxRecentWorkouts: 0,
          maxExerciseSessions: 0,
          maxExercises: 0,
        );
      }
      return const AiCoachContextRequest(
        scopes: {
          AiContextScope.user,
          AiContextScope.program,
          AiContextScope.workout,
          AiContextScope.exercisePerformance,
          AiContextScope.progress,
        },
        maxRecentWorkouts: 6,
        maxExerciseSessions: 3,
        maxExercises: 8,
      );
    }
    if (isProgress && !isNutrition && !isWorkout) {
      return const AiCoachContextRequest(
        scopes: {AiContextScope.user, AiContextScope.progress},
        maxRecentWorkouts: 0,
        maxExerciseSessions: 0,
        maxExercises: 0,
      );
    }
    return const AiCoachContextRequest(
      maxRecentWorkouts: 6,
      maxExerciseSessions: 3,
      maxExercises: 8,
    );
  }

  bool _containsAny(String value, List<String> terms) =>
      terms.any(value.contains);

  String? _exerciseQuery(String value) {
    for (final exercise in const [
      'lat pulldown',
      'bench press',
      'overhead press',
      'leg press',
      'barbell row',
      'barbell squat',
      'romanian deadlift',
      'deadlift',
      'pull up',
      'squat',
      'press',
      'row',
    ]) {
      if (value.contains(exercise)) return exercise;
    }
    return null;
  }

  String _normalize(String value) => value
      .replaceAll('İ', 'i')
      .replaceAll('I', 'ı')
      .toLowerCase()
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ı', 'i')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u');
}
