import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/programs/presentation/screens/program_screen.dart';
import 'package:fittrack/features/workouts/presentation/providers/workout_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'dinlenme gununde yarinki antrenmani acar ve tek gunu genisletir',
    (tester) async {
      final tomorrow = DateTime.now().add(const Duration(days: 1)).weekday;
      final followingDay = DateTime.now().add(const Duration(days: 2)).weekday;
      final program = _program([
        _day(
          id: 'tomorrow',
          weekday: tomorrow,
          title: 'Gün 2 - Çekiş',
          exercises: const [
            _ExerciseData('Lat Pulldown', 3, 10, 10),
            _ExerciseData('Seated Cable Row', 3, 10, 12),
          ],
        ),
        _day(
          id: 'following',
          weekday: followingDay,
          title: 'Gün 3 - Bacak',
          exercises: const [_ExerciseData('Barbell Squat', 4, 8, 8)],
        ),
      ]);

      await _pumpProgram(tester, program);

      expect(
        find.text('Bugün dinlenme günü. Yenilenmeye zaman ayır.'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Gün 2 - Çekiş'),
        350,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Yarınki antrenman'), findsOneWidget);
      expect(find.text('Lat Pulldown'), findsNothing);

      await tester.tap(find.text('Gün 2 - Çekiş'));
      await tester.pumpAndSettle();

      expect(find.text('Lat Pulldown'), findsOneWidget);
      expect(find.text('3 set × 10 tekrar'), findsOneWidget);
      expect(find.text('3 set × 10-12 tekrar'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Gün 3 - Bacak'),
        350,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(find.text('Gün 3 - Bacak'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Gün 3 - Bacak'));
      await tester.pumpAndSettle();

      expect(find.text('Lat Pulldown'), findsNothing);
      expect(find.text('Barbell Squat'), findsOneWidget);
      expect(find.text('4 set × 8 tekrar'), findsOneWidget);
    },
  );

  testWidgets('bugunun antrenmanini baslatma aksiyonunu korur', (tester) async {
    final program = _program([
      _day(
        id: 'today',
        weekday: DateTime.now().weekday,
        title: 'Gün 1 - İtiş',
        exercises: const [_ExerciseData('Bench Press', 3, 8, 10)],
      ),
    ]);

    await _pumpProgram(tester, program);

    expect(find.text('Antrenmanı başlat'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
  });
}

Future<void> _pumpProgram(WidgetTester tester, TrainingProgram program) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        activeProgramProvider.overrideWith((ref) async => program),
        activeWorkoutProvider.overrideWith((ref) async => null),
      ],
      child: const MaterialApp(home: Scaffold(body: ProgramScreen())),
    ),
  );
  await tester.pumpAndSettle();
}

TrainingProgram _program(List<ProgramDay> days) {
  return TrainingProgram(
    id: 'program-id',
    title: 'Push Pull Legs',
    description: 'Haftalık program',
    goal: 'muscle_gain',
    level: 'intermediate',
    daysPerWeek: days.length,
    equipment: const ['Barbell'],
    days: days,
  );
}

ProgramDay _day({
  required String id,
  required int weekday,
  required String title,
  required List<_ExerciseData> exercises,
}) {
  return ProgramDay(
    id: id,
    dayNumber: weekday,
    title: title,
    description: null,
    scheduledWeekday: weekday,
    exercises: [
      for (var index = 0; index < exercises.length; index++)
        ProgramExercise(
          id: '$id-exercise-$index',
          exerciseId: 'exercise-$index',
          name: exercises[index].name,
          primaryMuscleGroup: 'Test',
          equipment: 'Test',
          exerciseType: 'strength',
          sortOrder: index + 1,
          targetSets: exercises[index].sets,
          targetRepsMin: exercises[index].repsMin,
          targetRepsMax: exercises[index].repsMax,
        ),
    ],
  );
}

class _ExerciseData {
  const _ExerciseData(this.name, this.sets, this.repsMin, this.repsMax);

  final String name;
  final int sets;
  final int repsMin;
  final int repsMax;
}
