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
    final nutritionRecommendationKind = _nutritionRecommendationKind(
      normalized,
    );
    final isNutrition =
        nutritionRecommendationKind != AiNutritionRecommendationKind.none ||
        _containsAny(normalized, const [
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
    ]) || RegExp(r'\bpr\b').hasMatch(normalized);
    final isProgress = _containsAny(normalized, const [
      'kilo',
      'hedef',
      'ilerleme',
      'progress',
    ]);

    if (isNutrition && !isWorkout) {
      return AiCoachContextRequest(
        scopes: {
          AiContextScope.nutrition,
          if (nutritionRecommendationKind != AiNutritionRecommendationKind.none)
            AiContextScope.foodCandidates,
        },
        maxRecentWorkouts: 0,
        maxExerciseSessions: 0,
        maxExercises: 0,
        nutritionRecommendationKind: nutritionRecommendationKind,
        requestedNutritionTarget: _nutritionTarget(normalized),
        availableFoodQueries: _availableFoods(normalized),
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

  AiNutritionRecommendationKind _nutritionRecommendationKind(String value) {
    final asksWhatToEat = RegExp(
      r'\bne\s+(?:yiyebilirim|yiyim|yiyeyim|yesem|yemeliyim|yemem\s+gerekiyor|yemek)\b',
    ).hasMatch(value);
    final asksForSuggestion = RegExp(
      r'\b(?:bana\s+)?ne\s+onerirsin\b',
    ).hasMatch(value);
    final directRequest = RegExp(
      r'\b(?:yemek\s+oner|secenek\s+oner|ogun(?:u)?\s+olustur)\b',
    ).hasMatch(value);
    final asksToCloseProteinGap =
        value.contains('protein acig') &&
        RegExp(r'\bnasil\s+kapat').hasMatch(value);
    final asksToCompleteCalories =
        value.contains('kalori') &&
        RegExp(r'\bnasil\s+tamamla').hasMatch(value);
    final asksForFood =
        asksWhatToEat ||
        asksForSuggestion ||
        directRequest ||
        asksToCloseProteinGap ||
        asksToCompleteCalories ||
        value.contains('evde ');
    if (!asksForFood) return AiNutritionRecommendationKind.none;
    return _containsAny(value, const ['ogun', 'aksam', 'evde '])
        ? AiNutritionRecommendationKind.meal
        : AiNutritionRecommendationKind.singleFood;
  }

  AiRequestedNutritionTarget? _nutritionTarget(String value) {
    double? numberBefore(List<String> units) {
      for (final unit in units) {
        final match = RegExp(
          '(\\d+(?:[.,]\\d+)?)\\s*(?:$unit)',
        ).firstMatch(value);
        if (match != null) {
          return double.tryParse(match.group(1)!.replaceAll(',', '.'));
        }
      }
      return null;
    }

    final target = AiRequestedNutritionTarget(
      calories: numberBefore(const ['kcal', 'kalori']),
      proteinG: numberBefore(const ['g\\s*protein', 'gram\\s*protein']),
      carbohydrateG: numberBefore(const [
        'g\\s*karbonhidrat',
        'gram\\s*karbonhidrat',
      ]),
      fatG: numberBefore(const ['g\\s*yag', 'gram\\s*yag']),
    );
    return target.hasAny ? target : null;
  }

  List<String> _availableFoods(String value) {
    if (!value.contains('evde ')) return const [];
    final segment = value
        .split('evde ')[1]
        .split(RegExp(r'\b(?:var|ile|30|40|50|protein|kalori)\b'))
        .first;
    return segment
        .split(RegExp(r'\s*(?:,| ve )\s*'))
        .map((item) => item.trim())
        .where((item) => item.length > 1)
        .toList(growable: false);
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
