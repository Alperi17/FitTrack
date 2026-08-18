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

  testWidgets('antrenman detayini ve kisisel rekorlari gosterir', (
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

    await tester.scrollUntilVisible(
      find.text('Antrenman geçmişi'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Çekiş günü'), findsOneWidget);
    await tester.ensureVisible(find.text('Çekiş günü'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Çekiş günü'));
    await tester.pumpAndSettle();

    expect(find.text('Antrenman detayı'), findsOneWidget);
    expect(find.text('Lat Pulldown snapshot'), findsOneWidget);
    expect(find.text('70 kg × 10 tekrar'), findsOneWidget);
    expect(find.text('1200 kg'), findsWidgets);
    expect(find.text('Toplam hacim: 1200 kg'), findsOneWidget);
  });

  testWidgets('tum PR turleri ve beslenme grafikleri gorunur', (tester) async {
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

    await tester.scrollUntilVisible(
      find.text('Kişisel rekorlar'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    for (final label in [
      'Maksimum ağırlık',
      'Maksimum tekrar',
      'Maksimum hacim',
      'En uzun süre',
      'Maksimum mesafe',
      'En hızlı süre',
      'En uzun mesafe',
    ]) {
      await tester.scrollUntilVisible(
        find.text(label),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text(label), findsOneWidget);
    }
    await tester.scrollUntilVisible(
      find.text('Günlük kalori'),
      500,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Makro dağılımı'), findsOneWidget);
    expect(find.text('Mevcut günlük hedef'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class _EmptyRepository implements ProgressRepository {
  @override
  Future<Result<void>> addBodyMeasurement(
    AddBodyMeasurementInput input,
  ) async => const Success(null);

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
        proteinTargetG: null,
        carbohydrateTargetG: null,
        fatTargetG: null,
        averageCalories: null,
        nutritionLoggedDayCount: 0,
        weightHistory: const [],
        workoutHistory: const [],
        personalRecords: const [],
        nutritionHistory: const [],
      ),
    );
  }

  @override
  Future<Result<BodyMeasurementSeries>> loadBodyMeasurements(
    BodyMeasurementType type,
    ProgressRange range,
  ) async => Success(
    BodyMeasurementSeries(type: type, range: range, measurements: const []),
  );
}

class _DataRepository implements ProgressRepository {
  @override
  Future<Result<void>> addBodyMeasurement(
    AddBodyMeasurementInput input,
  ) async => const Success(null);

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
        proteinTargetG: 160,
        carbohydrateTargetG: 250,
        fatTargetG: 70,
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
        workoutHistory: [
          WorkoutHistoryItem(
            id: 'workout-1',
            title: 'Çekiş günü',
            programName: 'Push Pull Legs',
            dayName: 'Gün 2',
            status: 'completed',
            startedAt: DateTime(2026, 8, 10, 9),
            endedAt: DateTime(2026, 8, 10, 10),
            exercises: const [
              WorkoutHistoryExercise(
                id: 'exercise-1',
                name: 'Lat Pulldown snapshot',
                exerciseType: 'strength',
                sortOrder: 1,
                sets: [
                  WorkoutHistorySet(
                    id: 'set-1',
                    setNumber: 1,
                    weightKg: 70,
                    reps: 10,
                  ),
                  WorkoutHistorySet(
                    id: 'set-2',
                    setNumber: 2,
                    weightKg: 50,
                    reps: 10,
                  ),
                ],
              ),
            ],
          ),
        ],
        personalRecords: [
          for (final type in const [
            'max_weight',
            'max_reps',
            'max_volume',
            'max_duration',
            'max_distance',
            'fastest_time',
            'longest_distance',
          ])
            PersonalRecordItem(
              id: type,
              exerciseName: type.startsWith('max_')
                  ? 'Lat Pulldown'
                  : 'Koşu Bandı',
              recordType: type,
              value: 70,
              unit: 'kg',
              achievedAt: DateTime(2026, 8, 10),
            ),
        ],
        nutritionHistory: [
          DailyNutritionTotal(
            date: DateTime(2026, 8, 11),
            calories: 520,
            proteinG: 35,
            carbohydrateG: 60,
            fatG: 20,
          ),
        ],
      ),
    );
  }

  @override
  Future<Result<BodyMeasurementSeries>> loadBodyMeasurements(
    BodyMeasurementType type,
    ProgressRange range,
  ) async => Success(
    BodyMeasurementSeries(
      type: type,
      range: range,
      measurements: [
        BodyMeasurement(
          id: 'body-1',
          type: type,
          valueCm: 85,
          measuredAt: DateTime(2026, 8, 5),
        ),
        BodyMeasurement(
          id: 'body-2',
          type: type,
          valueCm: 82.5,
          measuredAt: DateTime(2026, 8, 11),
        ),
      ],
    ),
  );
}
