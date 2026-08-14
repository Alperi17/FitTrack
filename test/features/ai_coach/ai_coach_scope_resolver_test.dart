import 'package:fittrack/features/ai_coach/data/repositories/local_ai_coach_repository.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const resolver = AiCoachContextScopeResolver();

  test('nutrition sorusunda yalnız ilgili context kapsamını seçer', () {
    final request = resolver.resolve('Bugün 400 kalori kaldı, ne yiyebilirim?');
    expect(request.includes(AiContextScope.nutrition), isTrue);
    expect(request.includes(AiContextScope.foodCandidates), isTrue);
    expect(request.includes(AiContextScope.progress), isFalse);
    expect(request.includes(AiContextScope.workout), isFalse);
    expect(request.maxRecentWorkouts, 0);
  });

  group('nutrition recommendation routing', () {
    for (final question in const [
      'Ne yiyebilirim?',
      'Ne yiyim?',
      'Ne yesem?',
      'Ne yemem gerekiyor?',
      'Ne yemek?',
      'Ne önerirsin?',
      'Bana ne önerirsin?',
      'Yemek öner.',
      'Öğün oluştur.',
      'Ne yemeliyim?',
      'Kalan kalorilerimle ne yiyebilirim?',
      'Bugün kalan kalorilerimle ne yemem gerekiyor sence?',
      'Protein açığım var ne yiyebilirim?',
      'Protein açığımı nasıl kapatırım?',
      'Kalorimi nasıl tamamlarım?',
    ]) {
      test('"$question" öneri kapsamını seçer', () {
        final request = resolver.resolve(question);

        expect(request.includes(AiContextScope.nutrition), isTrue);
        expect(request.includes(AiContextScope.foodCandidates), isTrue);
        expect(
          request.nutritionRecommendationKind,
          isNot(AiNutritionRecommendationKind.none),
        );
      });
    }
  });

  group('nutrition bilgi soruları', () {
    for (final question in const [
      'Bugün kaç gram proteinim kaldı?',
      'Bugün kaç kalori kaldı?',
      'Makrolarım nasıl?',
      'Bugünkü beslenme özetim ne?',
    ]) {
      test('"$question" katalog kapsamını seçmez', () {
        final request = resolver.resolve(question);

        expect(request.includes(AiContextScope.nutrition), isTrue);
        expect(request.includes(AiContextScope.foodCandidates), isFalse);
        expect(
          request.nutritionRecommendationKind,
          AiNutritionRecommendationKind.none,
        );
      });
    }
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

  test('protein önerisi nutrition ve food candidates kapsamını seçer', () {
    final request = resolver.resolve(
      '30 gram protein açığım var, bana 5 seçenek öner.',
    );

    expect(request.includes(AiContextScope.nutrition), isTrue);
    expect(request.includes(AiContextScope.foodCandidates), isTrue);
    expect(
      request.nutritionRecommendationKind,
      AiNutritionRecommendationKind.singleFood,
    );
    expect(request.requestedNutritionTarget?.proteinG, 30);
  });

  test('öğün ve evdeki yiyecekler doğru parse edilir', () {
    final request = resolver.resolve(
      'Evde yumurta, yoğurt ve tavuk var. 30 g protein açığım var.',
    );

    expect(
      request.nutritionRecommendationKind,
      AiNutritionRecommendationKind.meal,
    );
    expect(request.availableFoodQueries, ['yumurta', 'yogurt', 'tavuk']);
    expect(request.requestedNutritionTarget?.proteinG, 30);
  });

  test('akşam öğünü için kalori ve protein hedefi okunur', () {
    final request = resolver.resolve(
      'Bugün 600 kcal ve 40 g protein kaldı. Akşam öğünü oluştur.',
    );

    expect(request.requestedNutritionTarget?.calories, 600);
    expect(request.requestedNutritionTarget?.proteinG, 40);
    expect(
      request.nutritionRecommendationKind,
      AiNutritionRecommendationKind.meal,
    );
  });
}
