import 'package:fittrack/features/gamification/domain/gamification_calculator.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const calculator = GamificationCalculator();

  group('XP and level', () {
    for (final value in const [0, 100, 499, 500, 1000]) {
      test('$value XP level ilerlemesini hesaplar', () {
        final level = calculator.levelForXp(value);
        expect(level.level, (value ~/ 500) + 1);
        expect(level.currentLevelXp, value % 500);
        expect(level.nextLevelXp, 500);
      });
    }

    test('her completed workout 100 XP verir', () {
      final summary = _calculate(completedWorkoutCount: 3);
      expect(summary.totalXp, 300);
      expect(summary.level, 1);
    });
  });

  group('weekly streak', () {
    test('mevcut haftadan geriye dogru Pazartesi-Pazar sayar', () {
      final streak = calculator.weeklyStreak([
        DateTime(2026, 8, 17),
        DateTime(2026, 8, 12),
        DateTime(2026, 8, 3),
        DateTime(2026, 7, 31),
      ], now: DateTime(2026, 8, 19));
      expect(streak, 4);
    });

    test('ayni hafta birden fazla workout tek hafta sayilir', () {
      final streak = calculator.weeklyStreak([
        DateTime(2026, 8, 17),
        DateTime(2026, 8, 19),
        DateTime(2026, 8, 10),
      ], now: DateTime(2026, 8, 20));
      expect(streak, 2);
    });

    test('mevcut hafta bosken onceki haftadan streak devam eder', () {
      final streak = calculator.weeklyStreak([
        DateTime(2026, 8, 12),
        DateTime(2026, 8, 3),
      ], now: DateTime(2026, 8, 17));
      expect(streak, 2);
    });

    test('arada bos hafta streaki sifirlar', () {
      final streak = calculator.weeklyStreak([
        DateTime(2026, 8, 18),
        DateTime(2026, 8, 3),
      ], now: DateTime(2026, 8, 19));
      expect(streak, 1);
    });

    test('mevcut ve onceki hafta bossa streak sifirdir', () {
      final streak = calculator.weeklyStreak([
        DateTime(2026, 8, 3),
      ], now: DateTime(2026, 8, 19));
      expect(streak, 0);
    });
  });

  group('achievements', () {
    test('Ilk Adim threshold alti, esit ve ustu', () {
      expect(_achievement(_calculate(), AchievementType.firstStep), isFalse);
      expect(
        _achievement(
          _calculate(completedWorkoutCount: 1),
          AchievementType.firstStep,
        ),
        isTrue,
      );
      expect(
        _achievement(
          _calculate(completedWorkoutCount: 2),
          AchievementType.firstStep,
        ),
        isTrue,
      );
    });

    test('Istikrar 4 haftalik streakte acilir', () {
      final threeWeeks = [
        DateTime(2026, 8, 17),
        DateTime(2026, 8, 10),
        DateTime(2026, 8, 3),
      ];
      final fourWeeks = [...threeWeeks, DateTime(2026, 7, 27)];
      expect(
        _achievement(
          _calculate(workoutDates: threeWeeks),
          AchievementType.consistency,
        ),
        isFalse,
      );
      expect(
        _achievement(
          _calculate(workoutDates: fourWeeks),
          AchievementType.consistency,
        ),
        isTrue,
      );
    });

    test('Beslenme Takipcisi distinct gun sayisini kullanir', () {
      final sixDays = List.generate(6, (index) => DateTime(2026, 8, index + 1));
      final sevenDays = [...sixDays, DateTime(2026, 8, 7)];
      expect(
        _achievement(
          _calculate(foodDates: [...sixDays, sixDays.first]),
          AchievementType.nutritionTracker,
        ),
        isFalse,
      );
      expect(
        _achievement(
          _calculate(foodDates: sevenDays),
          AchievementType.nutritionTracker,
        ),
        isTrue,
      );
    });

    test('Hidrasyon Rutini suyu gunluk toplar ve 2000 ml kullanir', () {
      final sixDays = _waterDays(6, 2000);
      final seventhSplit = [
        ...sixDays,
        WaterEntrySnapshot(date: DateTime(2026, 8, 7), amountMl: 750),
        WaterEntrySnapshot(date: DateTime(2026, 8, 7), amountMl: 1250),
      ];
      expect(
        _achievement(
          _calculate(waterEntries: [...sixDays, _water(7, 1999)]),
          AchievementType.hydrationRoutine,
        ),
        isFalse,
      );
      expect(
        _achievement(
          _calculate(waterEntries: seventhSplit),
          AchievementType.hydrationRoutine,
        ),
        isTrue,
      );
      expect(
        _achievement(
          _calculate(waterEntries: [...seventhSplit, _water(8, 2500)]),
          AchievementType.hydrationRoutine,
        ),
        isTrue,
      );
    });

    test('Vucut Analisti yalniz distinct whitelist tiplerini sayar', () {
      expect(
        _achievement(
          _calculate(bodyTypes: const ['waist', 'waist', 'weight', 'neck']),
          AchievementType.bodyAnalyst,
        ),
        isFalse,
      );
      expect(
        _achievement(
          _calculate(bodyTypes: const ['waist', 'chest', 'arm']),
          AchievementType.bodyAnalyst,
        ),
        isTrue,
      );
      expect(
        _achievement(
          _calculate(bodyTypes: const ['waist', 'chest', 'arm', 'hip']),
          AchievementType.bodyAnalyst,
        ),
        isTrue,
      );
    });
  });
}

GamificationSummary _calculate({
  int completedWorkoutCount = 0,
  List<DateTime> workoutDates = const [],
  List<DateTime> foodDates = const [],
  List<WaterEntrySnapshot> waterEntries = const [],
  List<String> bodyTypes = const [],
}) {
  return const GamificationCalculator().calculate(
    completedWorkoutCount: completedWorkoutCount,
    completedWorkoutDates: workoutDates,
    foodEntryDates: foodDates,
    waterEntries: waterEntries,
    bodyMeasurementTypes: bodyTypes,
    now: DateTime(2026, 8, 19),
  );
}

bool _achievement(GamificationSummary summary, AchievementType type) => summary
    .achievements
    .singleWhere((achievement) => achievement.type == type)
    .isUnlocked;

List<WaterEntrySnapshot> _waterDays(int count, int amount) =>
    List.generate(count, (index) => _water(index + 1, amount));

WaterEntrySnapshot _water(int day, int amount) =>
    WaterEntrySnapshot(date: DateTime(2026, 8, day), amountMl: amount);
