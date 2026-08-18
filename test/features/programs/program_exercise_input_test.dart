import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('strength set tekrar ve dinlenme DB sinirlarini uygular', () {
    const valid = ProgramExerciseInput(
      exerciseId: 'bench-id',
      exerciseType: 'strength',
      targetSets: 20,
      targetRepsMin: 1,
      targetRepsMax: 500,
      restSeconds: 3600,
    );
    const invalid = ProgramExerciseInput(
      exerciseId: 'bench-id',
      exerciseType: 'strength',
      targetSets: 21,
      targetRepsMin: 12,
      targetRepsMax: 8,
      restSeconds: 60,
    );

    expect(valid.validate(), isNull);
    expect(invalid.validate(), isNotNull);
  });

  test('cardio ve mobility icin sure veya mesafe hedefi gerekir', () {
    const withoutTarget = ProgramExerciseInput(
      exerciseId: 'run-id',
      exerciseType: 'cardio',
      targetSets: 1,
      restSeconds: 30,
    );
    const durationTarget = ProgramExerciseInput(
      exerciseId: 'mobility-id',
      exerciseType: 'mobility',
      targetSets: 2,
      targetDurationSeconds: 60,
      restSeconds: 0,
    );
    const distanceTarget = ProgramExerciseInput(
      exerciseId: 'run-id',
      exerciseType: 'cardio',
      targetSets: 1,
      targetDistanceKm: 5,
      restSeconds: 30,
    );

    expect(withoutTarget.validate(), isNotNull);
    expect(durationTarget.validate(), isNull);
    expect(distanceTarget.validate(), isNull);
  });
}
