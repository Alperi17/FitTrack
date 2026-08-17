import 'dart:async';

import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:fittrack/features/ai_coach/domain/repositories/ai_coach_repository.dart';
import 'package:fittrack/features/ai_coach/domain/services/ai_coach_service.dart';
import 'package:fittrack/features/ai_coach/presentation/providers/ai_coach_providers.dart';
import 'package:fittrack/features/ai_coach/presentation/screens/ai_coach_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Türkçe karakterleri input ve repository katmanında korur', (
    tester,
  ) async {
    const message =
        'Bugün kaç kalori ve proteinim kaldı? ç Ç ğ Ğ ı İ ö Ö ş Ş ü Ü';
    final repository = _Repository([
      const Success(AiCoachReply(message: 'Test cevabı')),
    ]);
    await _pump(tester, repository);

    await tester.enterText(find.byType(TextField), message);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller?.text,
      message,
    );

    await tester.tap(find.byTooltip('Gönder'));
    await tester.pumpAndSettle();

    expect(repository.questions.single.message, message);
    expect(find.text(message), findsOneWidget);
  });

  testWidgets('empty state ve gönderilen mesajı gösterir', (tester) async {
    final repository = _Repository([
      const Success(
        AiCoachReply(
          message: 'Bugün 400 kcal ve 40 g protein kaldı.',
          suggestions: ['Öğün öner'],
        ),
      ),
    ]);
    await _pump(tester, repository);

    expect(find.text('FitTrack AI Coach'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Kaç kalorim kaldı?');
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pumpAndSettle();

    expect(find.text('Kaç kalorim kaldı?'), findsOneWidget);
    expect(find.text('Bugün 400 kcal ve 40 g protein kaldı.'), findsOneWidget);
    expect(find.text('Öğün öner'), findsOneWidget);
  });

  testWidgets('loading sırasında çift gönderimi engeller', (tester) async {
    final completer = Completer<Result<AiCoachReply>>();
    final repository = _Repository([], pending: completer);
    await _pump(tester, repository);

    await tester.enterText(find.byType(TextField), 'Yarınki antrenmanım ne?');
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(TextField).evaluate().single.widget, isA<TextField>());
    expect(repository.calls, 1);
    await tester.tap(find.byTooltip('Gönder'), warnIfMissed: false);
    expect(repository.calls, 1);

    completer.complete(const Success(AiCoachReply(message: 'Yarın çekiş.')));
    await tester.pumpAndSettle();
  });

  testWidgets('hata gösterir ve aynı mesajı tekrar dener', (tester) async {
    final repository = _Repository([
      const Failure(UnknownAppException('AI geçici olarak kullanılamıyor.')),
      const Success(AiCoachReply(message: 'Tekrar deneme başarılı.')),
    ]);
    await _pump(tester, repository);

    await tester.enterText(find.byType(TextField), 'Durumum ne?');
    await tester.tap(find.byTooltip('Gönder'));
    await tester.pumpAndSettle();
    expect(find.text('AI geçici olarak kullanılamıyor.'), findsOneWidget);

    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();
    expect(find.text('Tekrar deneme başarılı.'), findsOneWidget);
    expect(repository.calls, 2);
  });
}

Future<void> _pump(WidgetTester tester, AiCoachRepository repository) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [aiCoachRepositoryProvider.overrideWithValue(repository)],
      child: MaterialApp(theme: AppTheme.light, home: const AiCoachScreen()),
    ),
  );
}

class _Repository implements AiCoachRepository {
  _Repository(this.results, {this.pending});

  final List<Result<AiCoachReply>> results;
  final Completer<Result<AiCoachReply>>? pending;
  int calls = 0;
  final questions = <AiCoachQuestion>[];

  @override
  Future<Result<AiCoachReply>> answer(AiCoachQuestion question) async {
    questions.add(question);
    final index = calls++;
    if (pending != null) return pending!.future;
    return results[index];
  }

  @override
  Future<Result<AiCoachContext>> buildContext(AiCoachContextRequest request) =>
      throw UnimplementedError();
}
