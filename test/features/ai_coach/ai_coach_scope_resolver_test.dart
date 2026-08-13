import 'package:fittrack/features/ai_coach/data/repositories/local_ai_coach_repository.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const resolver = AiCoachContextScopeResolver();

  test('nutrition sorusunda yalnız ilgili context kapsamını seçer', () {
    final request = resolver.resolve('Bugün 400 kalori kaldı, ne yiyebilirim?');
    expect(request.includes(AiContextScope.nutrition), isTrue);
    expect(request.includes(AiContextScope.progress), isTrue);
    expect(request.includes(AiContextScope.workout), isFalse);
    expect(request.maxRecentWorkouts, 0);
  });

  test('workout ve progressive overload sorusunda performansı seçer', () {
    final request = resolver.resolve(
      'Yarın lat pulldown ağırlığında nasıl progressive overload yapmalıyım?',
    );
    expect(request.includes(AiContextScope.program), isTrue);
    expect(request.includes(AiContextScope.workout), isTrue);
    expect(request.includes(AiContextScope.exercisePerformance), isTrue);
    expect(request.includes(AiContextScope.nutrition), isFalse);
    expect(request.maxExerciseSessions, 3);
    expect(request.exerciseQuery, 'lat pulldown');
    expect(request.maxExercises, 1);
  });

  test('yarınki program sorusunda gereksiz workout geçmişini yüklemez', () {
    final request = resolver.resolve('Yarınki antrenmanım ne?');

    expect(request.includes(AiContextScope.program), isTrue);
    expect(request.includes(AiContextScope.workout), isFalse);
    expect(request.includes(AiContextScope.exercisePerformance), isFalse);
    expect(request.includes(AiContextScope.progress), isFalse);
    expect(request.maxRecentWorkouts, 0);
  });
}
