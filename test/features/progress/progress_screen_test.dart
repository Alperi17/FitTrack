import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/domain/repositories/progress_repository.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:fittrack/features/progress/presentation/screens/progress_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('veri yokken progress empty state gosterir', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          progressRepositoryProvider.overrideWithValue(_EmptyRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: ProgressScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('İlerleme'), findsOneWidget);
    expect(
      find.textContaining('İlerleme verin henüz oluşmadı'),
      findsOneWidget,
    );
    expect(find.text('7 gün'), findsOneWidget);
    expect(find.text('30 gün'), findsOneWidget);
  });

  testWidgets('gercek ilerleme degerlerini ve kilo grafigini gosterir', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          progressRepositoryProvider.overrideWithValue(_DataRepository()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: ProgressScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('75.0 kg'), findsOneWidget);
    expect(find.text('80.0 kg'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('İlk kayıttan beri -3.0 kg'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('İlk kayıttan beri -3.0 kg'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('3036 kcal'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('3036 kcal'), findsOneWidget);
    expect(find.text('520 kcal'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _EmptyRepository implements ProgressRepository {
  @override
  Future<Result<void>> addWeight(AddWeightInput input) async =>
      const Success(null);

  @override
  Future<Result<ProgressSummary>> loadProgress(ProgressRange range) async {
    return Success(
      ProgressSummary(
        range: range,
        currentWeightKg: null,
        targetWeightKg: null,
        weightChangeKg: null,
        remainingWeightKg: null,
        completedWorkoutsThisWeek: 0,
        totalCompletedWorkouts: 0,
        personalRecordCount: 0,
        dailyCalorieTarget: null,
        averageCalories: null,
        nutritionLoggedDayCount: 0,
        weightHistory: const [],
        nutritionHistory: const [],
      ),
    );
  }
}

class _DataRepository implements ProgressRepository {
  @override
  Future<Result<void>> addWeight(AddWeightInput input) async =>
      const Success(null);

  @override
  Future<Result<ProgressSummary>> loadProgress(ProgressRange range) async {
    return Success(
      ProgressSummary(
        range: range,
        currentWeightKg: 75,
        targetWeightKg: 80,
        weightChangeKg: -3,
        remainingWeightKg: 5,
        completedWorkoutsThisWeek: 2,
        totalCompletedWorkouts: 8,
        personalRecordCount: 3,
        dailyCalorieTarget: 3036,
        averageCalories: 520,
        nutritionLoggedDayCount: 1,
        weightHistory: [
          WeightMeasurement(
            id: 'weight-1',
            valueKg: 78,
            measuredAt: DateTime(2026, 8, 5),
          ),
          WeightMeasurement(
            id: 'weight-2',
            valueKg: 75,
            measuredAt: DateTime(2026, 8, 11),
          ),
        ],
        nutritionHistory: [
          DailyNutritionTotal(date: DateTime(2026, 8, 11), calories: 520),
        ],
      ),
    );
  }
}
