import 'package:fittrack/features/ai_coach/domain/models/ai_coach_context.dart';

class AiProgressiveOverloadAnalyzer {
  const AiProgressiveOverloadAnalyzer();

  ({
    AiProgressiveOverloadSignals signals,
    AiProgressiveOverloadRecommendation recommendation,
  })
  analyze({
    required List<AiExerciseSessionContext> sessions,
    required List<AiPersonalRecordContext> personalRecords,
    required AiPlannedExerciseContext? programTarget,
  }) {
    final latest = sessions.firstOrNull;
    final previous = sessions.length > 1 ? sessions[1] : null;
    final latestWeight = _maxWeight(latest);
    final previousWeight = _maxWeight(previous);
    final latestReps = _totalReps(latest);
    final previousReps = _totalReps(previous);
    final volumeChange =
        latest == null || previous == null || previous.totalVolumeKg <= 0
        ? null
        : ((latest.totalVolumeKg - previous.totalVolumeKg) /
                  previous.totalVolumeKg) *
              100;
    final weightChange = latestWeight == null || previousWeight == null
        ? null
        : latestWeight - previousWeight;
    final repetitionChange = latestReps == null || previousReps == null
        ? null
        : latestReps - previousReps;
    final sufficient = sessions.length >= 2;
    final inProgram = programTarget != null;
    final hasStrengthData = latestWeight != null && latestReps != null;
    final signals = AiProgressiveOverloadSignals(
      sessionCount: sessions.length,
      hasSufficientHistory: sufficient,
      isInActiveProgram: inProgram,
      weightChangeKg: weightChange,
      repetitionChange: repetitionChange,
      volumeChangePercent: volumeChange,
      weightIncreased: (weightChange ?? 0) > 0,
      repetitionsIncreased: (repetitionChange ?? 0) > 0,
      volumeIncreased: (volumeChange ?? 0) > 0,
      performanceDeclined:
          (volumeChange ?? 0) < -5 ||
          ((weightChange ?? 0) < 0 && (repetitionChange ?? 0) <= 0),
      hasPersonalRecord: personalRecords.isNotEmpty,
    );

    if (!inProgram) {
      return (
        signals: signals,
        recommendation: const AiProgressiveOverloadRecommendation(
          canRecommend: false,
          confidence: 'low',
          reasonCode: 'exercise_not_in_active_program',
        ),
      );
    }
    if (!sufficient || !hasStrengthData) {
      return (
        signals: signals,
        recommendation: AiProgressiveOverloadRecommendation(
          canRecommend: false,
          confidence: 'low',
          reasonCode: 'insufficient_history',
          targetSets: programTarget.targetSets,
          targetRepsMin: programTarget.targetRepsMin,
          targetRepsMax: programTarget.targetRepsMax,
        ),
      );
    }

    final reachedTopOfRange = _reachedTopOfRange(
      latest!,
      programTarget.targetRepsMax,
      programTarget.targetSets,
    );
    final shouldIncrease = reachedTopOfRange && !signals.performanceDeclined;
    return (
      signals: signals,
      recommendation: AiProgressiveOverloadRecommendation(
        canRecommend: true,
        confidence: sessions.length >= 3 ? 'high' : 'medium',
        reasonCode: shouldIncrease
            ? 'top_of_rep_range_reached'
            : signals.performanceDeclined
            ? 'performance_declined_hold_load'
            : 'build_repetitions_at_current_load',
        suggestedWeightKg: shouldIncrease
            ? _roundToHalf(latestWeight + 2.5)
            : _roundToHalf(latestWeight),
        targetSets: programTarget.targetSets,
        targetRepsMin: programTarget.targetRepsMin,
        targetRepsMax: programTarget.targetRepsMax,
      ),
    );
  }

  double? _maxWeight(AiExerciseSessionContext? session) {
    final weights = session?.sets
        .map((set) => set.weightKg)
        .whereType<double>();
    if (weights == null || weights.isEmpty) return null;
    return weights.reduce((first, second) => first > second ? first : second);
  }

  int? _totalReps(AiExerciseSessionContext? session) {
    final reps = session?.sets.map((set) => set.reps).whereType<int>().toList();
    if (reps == null || reps.isEmpty) return null;
    return reps.fold<int>(0, (sum, value) => sum + value);
  }

  bool _reachedTopOfRange(
    AiExerciseSessionContext session,
    int? targetRepsMax,
    int? targetSets,
  ) {
    if (targetRepsMax == null || session.sets.isEmpty) return false;
    if (targetSets != null && session.sets.length < targetSets) return false;
    return session.sets.every(
      (set) => set.reps != null && set.reps! >= targetRepsMax,
    );
  }

  double _roundToHalf(double value) => (value * 2).round() / 2;
}
