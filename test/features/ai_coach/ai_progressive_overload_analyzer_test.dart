import 'package:fittrack/features/ai_coach/data/services/ai_progressive_overload_analyzer.dart';
import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const analyzer = AiProgressiveOverloadAnalyzer();
  const target = AiPlannedExerciseContext(
    exerciseId: 'lat',
    name: 'Lat Pulldown',
    order: 1,
    targetSets: 3,
    targetRepsMin: 8,
    targetRepsMax: 10,
  );

  test('ilk seans için sayısal öneri üretmez', () {
    final result = analyzer.analyze(
      sessions: [
        _session(55, [10, 9, 8], 1),
      ],
      personalRecords: const [],
      programTarget: target,
    );
    expect(result.recommendation.canRecommend, isFalse);
    expect(result.recommendation.suggestedWeightKg, isNull);
    expect(result.recommendation.reasonCode, 'insufficient_history');
  });

  test('ağırlık tekrar ve hacim artışını algılar', () {
    final result = analyzer.analyze(
      sessions: [
        _session(55, [10, 10, 10], 2),
        _session(52.5, [10, 9, 9], 1),
      ],
      personalRecords: [
        AiPersonalRecordContext(
          type: 'max_weight',
          value: 55,
          unit: 'kg',
          achievedAt: DateTime(2026, 8, 2),
        ),
      ],
      programTarget: target,
    );
    expect(result.signals.weightIncreased, isTrue);
    expect(result.signals.repetitionsIncreased, isTrue);
    expect(result.signals.volumeIncreased, isTrue);
    expect(result.signals.hasPersonalRecord, isTrue);
    expect(result.recommendation.canRecommend, isTrue);
    expect(result.recommendation.suggestedWeightKg, 57.5);
  });

  test('programda olmayan egzersize öneri uydurmaz', () {
    final result = analyzer.analyze(
      sessions: [
        _session(55, [10, 10, 10], 2),
        _session(50, [10, 10, 10], 1),
      ],
      personalRecords: const [],
      programTarget: null,
    );
    expect(result.recommendation.canRecommend, isFalse);
    expect(result.recommendation.reasonCode, 'exercise_not_in_active_program');
  });

  test('aynı ağırlıkta tekrar artışını ayrı sinyal olarak algılar', () {
    final result = analyzer.analyze(
      sessions: [
        _session(55, [10, 10, 9], 2),
        _session(55, [9, 9, 9], 1),
      ],
      personalRecords: const [],
      programTarget: target,
    );
    expect(result.signals.weightIncreased, isFalse);
    expect(result.signals.repetitionsIncreased, isTrue);
    expect(result.signals.volumeIncreased, isTrue);
  });

  test('hacim düşüşünde ağırlığı artırmaz', () {
    final result = analyzer.analyze(
      sessions: [
        _session(50, [8, 8, 8], 2),
        _session(55, [10, 10, 10], 1),
      ],
      personalRecords: const [],
      programTarget: target,
    );
    expect(result.signals.performanceDeclined, isTrue);
    expect(result.recommendation.suggestedWeightKg, 50);
    expect(result.recommendation.reasonCode, 'performance_declined_hold_load');
  });
}

AiExerciseSessionContext _session(double weight, List<int> reps, int day) {
  final sets = [
    for (var index = 0; index < reps.length; index++)
      AiCompletedSetContext(
        setNumber: index + 1,
        weightKg: weight,
        reps: reps[index],
      ),
  ];
  return AiExerciseSessionContext(
    name: 'Lat Pulldown',
    performedAt: DateTime(2026, 8, day),
    sets: sets,
    totalVolumeKg: sets.fold(0, (sum, set) => sum + set.volumeKg),
  );
}
