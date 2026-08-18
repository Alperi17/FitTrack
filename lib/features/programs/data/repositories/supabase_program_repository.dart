import 'dart:convert';

import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/programs/data/services/program_service.dart';
import 'package:fittrack/features/programs/domain/models/program_exercise_input.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/domain/repositories/program_repository.dart';

class SupabaseProgramRepository extends RepositoryBase
    implements ProgramRepository {
  const SupabaseProgramRepository(this._service);

  final ProgramDataSource _service;

  @override
  Future<Result<List<TrainingProgram>>> loadCatalog() {
    return guard(() async {
      final raw = await _service.loadCatalog();
      final goal = raw.userTargets?['main_goal'] as String?;
      final level = raw.userTargets?['training_level'] as String?;
      return raw.templates
          .map(
            (template) => _mapTemplate(
              template,
              isRecommended:
                  template['goal'] == goal && template['level'] == level,
            ),
          )
          .toList(growable: false);
    });
  }

  @override
  Future<Result<TrainingProgram>> loadTemplate(String templateId) {
    return guard(
      () async => _mapTemplate(await _service.loadTemplate(templateId)),
    );
  }

  @override
  Future<Result<TrainingProgram?>> loadActiveProgram() {
    return guard(() async {
      final raw = await _service.loadActiveProgram();
      return raw == null ? null : _mapActiveProgram(raw);
    });
  }

  @override
  Future<Result<String>> joinProgram(String templateId) {
    return guard(() => _service.joinProgram(templateId));
  }

  @override
  Future<Result<void>> addExercise(
    String programDayId,
    ProgramExerciseInput input,
  ) {
    return guard(() async {
      _validate(input);
      await _service.addExercise(programDayId, input.toPayload());
    });
  }

  @override
  Future<Result<void>> updateExercise(
    String programExerciseId,
    ProgramExerciseInput input,
  ) {
    return guard(() async {
      _validate(input);
      await _service.updateExercise(programExerciseId, input.toPayload());
    });
  }

  @override
  Future<Result<void>> deleteExercise(String programExerciseId) {
    return guard(() => _service.deleteExercise(programExerciseId));
  }

  static void _validate(ProgramExerciseInput input) {
    final validationError = input.validate();
    if (validationError != null) throw FormatException(validationError);
  }

  static TrainingProgram _mapTemplate(
    Map<String, dynamic> raw, {
    bool isRecommended = false,
  }) {
    return TrainingProgram(
      id: raw['id'] as String,
      title: _decodeLegacyUtf8(raw['title'] as String),
      description: _decodeLegacyUtf8(raw['description'] as String),
      goal: raw['goal'] as String,
      level: raw['level'] as String,
      daysPerWeek: _integer(raw['days_per_week']),
      splitType: raw['split_type'] as String? ?? 'full_body',
      equipment: _decodedStrings(raw['equipment_requirements']),
      days: _mapDays(
        raw['program_template_days'],
        exerciseKey: 'program_template_exercises',
      ),
      isRecommended: isRecommended,
    );
  }

  static TrainingProgram _mapActiveProgram(Map<String, dynamic> raw) {
    final source = raw['source'] as Map<String, dynamic>?;
    final days = _mapDays(
      raw['user_program_days'],
      exerciseKey: 'user_program_exercises',
    );
    return TrainingProgram(
      id: raw['id'] as String,
      sourceTemplateId: raw['source_template_id'] as String?,
      title: _decodeLegacyUtf8(raw['name'] as String),
      description: _decodeLegacyUtf8(raw['description'] as String? ?? ''),
      goal: source?['goal'] as String? ?? 'general_fitness',
      level: source?['level'] as String? ?? 'beginner',
      daysPerWeek: _integer(source?['days_per_week'] ?? days.length),
      splitType: source?['split_type'] as String? ?? 'full_body',
      equipment: _decodedStrings(source?['equipment_requirements']),
      days: days,
    );
  }

  static List<ProgramDay> _mapDays(
    Object? rawDays, {
    required String exerciseKey,
  }) {
    final days = (rawDays as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(
          (day) => ProgramDay(
            id: day['id'] as String,
            dayNumber: _integer(day['day_number']),
            title: _decodeLegacyUtf8(day['title'] as String),
            description: switch (day['description']) {
              final String value => _decodeLegacyUtf8(value),
              _ => null,
            },
            scheduledWeekday: (day['scheduled_weekday'] as num?)?.toInt(),
            exercises: _mapExercises(day[exerciseKey]),
          ),
        )
        .toList();
    days.sort((first, second) => first.dayNumber.compareTo(second.dayNumber));
    return days;
  }

  static List<ProgramExercise> _mapExercises(Object? rawExercises) {
    final exercises = (rawExercises as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map((raw) {
          final exercise = raw['exercise'] as Map<String, dynamic>;
          return ProgramExercise(
            id: raw['id'] as String,
            exerciseId: exercise['id'] as String,
            name: _decodeLegacyUtf8(exercise['name'] as String),
            primaryMuscleGroup: _decodeLegacyUtf8(
              exercise['primary_muscle_group'] as String,
            ),
            equipment: _decodeLegacyUtf8(exercise['equipment'] as String),
            exerciseType: exercise['exercise_type'] as String,
            sortOrder: _integer(raw['sort_order']),
            targetSets: _nullableInteger(raw['target_sets']),
            targetRepsMin: _nullableInteger(raw['target_reps_min']),
            targetRepsMax: _nullableInteger(raw['target_reps_max']),
            targetDurationSeconds: _nullableInteger(
              raw['target_duration_seconds'],
            ),
            targetDistanceKm: (raw['target_distance_km'] as num?)?.toDouble(),
            restSeconds: _nullableInteger(raw['rest_seconds']),
          );
        })
        .toList();
    exercises.sort(
      (first, second) => first.sortOrder.compareTo(second.sortOrder),
    );
    return exercises;
  }

  static List<String> _decodedStrings(Object? value) {
    return (value as List<dynamic>? ?? const [])
        .cast<String>()
        .map(_decodeLegacyUtf8)
        .toList(growable: false);
  }

  static String _decodeLegacyUtf8(String value) {
    if (!value.contains(RegExp(r'[ÃÄÅÂ]'))) {
      return value;
    }

    final bytes = <int>[];
    for (final rune in value.runes) {
      final byte = _windows1252Bytes[rune] ?? (rune <= 0xff ? rune : null);
      if (byte == null) {
        return value;
      }
      bytes.add(byte);
    }

    try {
      return utf8.decode(bytes);
    } on FormatException {
      return value;
    }
  }

  static const _windows1252Bytes = <int, int>{
    0x20ac: 0x80,
    0x201a: 0x82,
    0x0192: 0x83,
    0x201e: 0x84,
    0x2026: 0x85,
    0x2020: 0x86,
    0x2021: 0x87,
    0x02c6: 0x88,
    0x2030: 0x89,
    0x0160: 0x8a,
    0x2039: 0x8b,
    0x0152: 0x8c,
    0x017d: 0x8e,
    0x2018: 0x91,
    0x2019: 0x92,
    0x201c: 0x93,
    0x201d: 0x94,
    0x2022: 0x95,
    0x2013: 0x96,
    0x2014: 0x97,
    0x02dc: 0x98,
    0x2122: 0x99,
    0x0161: 0x9a,
    0x203a: 0x9b,
    0x0153: 0x9c,
    0x017e: 0x9e,
    0x0178: 0x9f,
  };

  static int _integer(Object? value) => (value as num?)?.toInt() ?? 0;

  static int? _nullableInteger(Object? value) => (value as num?)?.toInt();
}
