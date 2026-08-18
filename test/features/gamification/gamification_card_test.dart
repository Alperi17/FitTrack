import 'dart:async';

import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:fittrack/features/gamification/presentation/widgets/gamification_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('loading durumu kompakt gosterilir', (tester) async {
    final pending = Completer<GamificationSummary>();
    await _pump(tester, (ref) => pending.future, settle: false);
    expect(find.byKey(const Key('gamification-loading')), findsOneWidget);
  });

  testWidgets('error durumu Dashboard disinda retry gosterir', (tester) async {
    await _pump(tester, (ref) async => throw StateError('load failed'));
    expect(find.byKey(const Key('gamification-error')), findsOneWidget);
    expect(find.byKey(const Key('retry-gamification')), findsOneWidget);
  });

  testWidgets('level XP streak ve bes basarimi gosterir', (tester) async {
    await _pump(tester, (ref) async => _summary);
    expect(find.text('Seviye 2'), findsOneWidget);
    expect(find.text('600 XP'), findsOneWidget);
    expect(find.text('100/500 XP'), findsOneWidget);
    expect(find.text('3 hafta'), findsOneWidget);
    expect(find.text('3/5'), findsOneWidget);
    expect(find.byKey(const Key('level-progress')), findsOneWidget);
    for (final type in AchievementType.values) {
      expect(find.byKey(Key('achievement-${type.name}')), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('dar ekranda buyuk text scale tasma yapmaz', (tester) async {
    await _pump(
      tester,
      (ref) async => _summary,
      textScaler: const TextScaler.linear(1.3),
    );

    expect(find.byKey(const Key('gamification-data')), findsOneWidget);
    expect(find.text('Seviye 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

typedef _Builder = Future<GamificationSummary> Function(Ref ref);

Future<void> _pump(
  WidgetTester tester,
  _Builder builder, {
  bool settle = true,
  TextScaler textScaler = TextScaler.noScaling,
}) async {
  tester.view.physicalSize = const Size(360, 640);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ProviderScope(
      retry: (retryCount, error) => null,
      overrides: [gamificationSummaryProvider.overrideWith(builder)],
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: MediaQuery(
            data: MediaQueryData(
              size: const Size(360, 640),
              textScaler: textScaler,
            ),
            child: const SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: GamificationCard(),
            ),
          ),
        ),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

const _summary = GamificationSummary(
  totalXp: 600,
  level: 2,
  currentLevelXp: 100,
  nextLevelXp: 500,
  weeklyStreak: 3,
  achievements: [
    Achievement(type: AchievementType.firstStep, isUnlocked: true),
    Achievement(type: AchievementType.consistency, isUnlocked: true),
    Achievement(type: AchievementType.nutritionTracker, isUnlocked: true),
    Achievement(type: AchievementType.hydrationRoutine, isUnlocked: false),
    Achievement(type: AchievementType.bodyAnalyst, isUnlocked: false),
  ],
);
