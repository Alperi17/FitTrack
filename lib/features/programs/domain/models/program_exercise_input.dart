class ProgramExerciseInput {
  const ProgramExerciseInput({
    required this.exerciseId,
    required this.exerciseType,
    this.targetSets,
    this.targetRepsMin,
    this.targetRepsMax,
    this.targetDurationSeconds,
    this.targetDistanceKm,
    this.restSeconds,
  });

  final String exerciseId;
  final String exerciseType;
  final int? targetSets;
  final int? targetRepsMin;
  final int? targetRepsMax;
  final int? targetDurationSeconds;
  final double? targetDistanceKm;
  final int? restSeconds;

  String? validate() {
    if (exerciseId.isEmpty) return 'Egzersiz seçilmelidir.';
    if (!const {'strength', 'cardio', 'mobility'}.contains(exerciseType)) {
      return 'Egzersiz türü desteklenmiyor.';
    }
    if (targetSets == null || targetSets! < 1 || targetSets! > 20) {
      return 'Set sayısı 1 ile 20 arasında olmalıdır.';
    }
    if (restSeconds == null || restSeconds! < 0 || restSeconds! > 3600) {
      return 'Dinlenme süresi 0 ile 3600 saniye arasında olmalıdır.';
    }

    if (exerciseType == 'strength') {
      if (targetRepsMin == null || targetRepsMin! < 1 || targetRepsMin! > 500) {
        return 'Minimum tekrar 1 ile 500 arasında olmalıdır.';
      }
      if (targetRepsMax == null ||
          targetRepsMax! < targetRepsMin! ||
          targetRepsMax! > 500) {
        return 'Maksimum tekrar minimum tekrardan az olmamalıdır.';
      }
      return null;
    }

    final hasDuration = targetDurationSeconds != null;
    final hasDistance = targetDistanceKm != null;
    if (!hasDuration && !hasDistance) {
      return 'Süre veya mesafe hedeflerinden en az biri girilmelidir.';
    }
    if (hasDuration && targetDurationSeconds! <= 0) {
      return 'Süre 0 saniyeden büyük olmalıdır.';
    }
    if (hasDistance && targetDistanceKm! <= 0) {
      return 'Mesafe 0 km’den büyük olmalıdır.';
    }
    return null;
  }

  Map<String, dynamic> toPayload() => {
    'exercise_id': exerciseId,
    'target_sets': targetSets,
    'target_reps_min': exerciseType == 'strength' ? targetRepsMin : null,
    'target_reps_max': exerciseType == 'strength' ? targetRepsMax : null,
    'target_duration_seconds': exerciseType == 'strength'
        ? null
        : targetDurationSeconds,
    'target_distance_km': exerciseType == 'strength' ? null : targetDistanceKm,
    'rest_seconds': restSeconds,
  };
}
