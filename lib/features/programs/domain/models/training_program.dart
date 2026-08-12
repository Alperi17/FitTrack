class TrainingProgram {
  const TrainingProgram({
    required this.id,
    required this.title,
    required this.description,
    required this.goal,
    required this.level,
    required this.daysPerWeek,
    required this.equipment,
    required this.days,
    this.splitType = 'full_body',
    this.sourceTemplateId,
    this.isRecommended = false,
  });

  final String id;
  final String? sourceTemplateId;
  final String title;
  final String description;
  final String goal;
  final String level;
  final int daysPerWeek;
  final String splitType;
  final List<String> equipment;
  final List<ProgramDay> days;
  final bool isRecommended;

  int get exerciseCount =>
      days.fold(0, (total, day) => total + day.exercises.length);

  String get splitLabel => switch (splitType) {
    'full_body' => 'Full Body',
    'push_pull_legs' => 'Push / Pull / Legs',
    'upper_lower' => 'Upper / Lower',
    'body_part' => 'Bölgesel Split',
    'strength' => 'Güç Odaklı',
    'hybrid' => 'Hibrit Split',
    _ => splitType,
  };

  ProgramDay? dayForWeekday(int weekday) {
    for (final day in days) {
      if (day.scheduledWeekday == weekday) return day;
    }
    return null;
  }
}

class ProgramDay {
  const ProgramDay({
    required this.id,
    required this.dayNumber,
    required this.title,
    required this.description,
    required this.exercises,
    this.scheduledWeekday,
  });

  final String id;
  final int dayNumber;
  final String title;
  final String? description;
  final int? scheduledWeekday;
  final List<ProgramExercise> exercises;
}

class ProgramExercise {
  const ProgramExercise({
    required this.id,
    required this.exerciseId,
    required this.name,
    required this.primaryMuscleGroup,
    required this.equipment,
    required this.exerciseType,
    required this.sortOrder,
    this.targetSets,
    this.targetRepsMin,
    this.targetRepsMax,
    this.targetDurationSeconds,
    this.targetDistanceKm,
    this.restSeconds,
  });

  final String id;
  final String exerciseId;
  final String name;
  final String primaryMuscleGroup;
  final String equipment;
  final String exerciseType;
  final int sortOrder;
  final int? targetSets;
  final int? targetRepsMin;
  final int? targetRepsMax;
  final int? targetDurationSeconds;
  final double? targetDistanceKm;
  final int? restSeconds;

  String get targetLabel {
    if (targetDurationSeconds != null) {
      final minutes = targetDurationSeconds! ~/ 60;
      final seconds = targetDurationSeconds! % 60;
      final duration = minutes > 0
          ? '$minutes dk${seconds > 0 ? ' $seconds sn' : ''}'
          : '$seconds sn';
      return targetSets == null || targetSets == 1
          ? duration
          : '$targetSets x $duration';
    }
    if (targetDistanceKm != null) {
      return '${targetDistanceKm!.toStringAsFixed(1)} km';
    }
    if (targetSets != null && targetRepsMin != null) {
      final repetitions =
          targetRepsMax == null || targetRepsMax == targetRepsMin
          ? '$targetRepsMin'
          : '$targetRepsMin-$targetRepsMax';
      return '$targetSets x $repetitions';
    }
    return 'Hedef belirtilmedi';
  }
}
