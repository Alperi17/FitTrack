import 'dart:convert';

import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/workouts/data/services/workout_service.dart';
import 'package:fittrack/features/workouts/domain/models/workout_session.dart';
import 'package:fittrack/features/workouts/domain/repositories/workout_repository.dart';

class SupabaseWorkoutRepository extends RepositoryBase
    implements WorkoutRepository {
  const SupabaseWorkoutRepository(this._service);

  final WorkoutDataSource _service;

  @override
  Future<Result<WorkoutSessionModel?>> loadActiveWorkout() {
    return guard(() async {
      final raw = await _service.loadActiveWorkout();
      return raw == null ? null : _mapSession(raw);
    });
  }

  @override
  Future<Result<WorkoutSessionModel>> loadWorkout(String sessionId) {
    return guard(
      () async => _mapSession(await _service.loadWorkout(sessionId)),
    );
  }

  @override
  Future<Result<String>> startWorkout(String programDayId) {
    return guard(() => _service.startWorkout(programDayId));
  }

  @override
  Future<Result<void>> completeSet(String setId, WorkoutSetInput input) {
    return guard(() => _service.completeSet(setId, input));
  }

  @override
  Future<Result<void>> cancelWorkout(String sessionId) {
    return guard(() => _service.cancelWorkout(sessionId));
  }

  @override
  Future<Result<WorkoutSummary>> completeWorkout(String sessionId) {
    return guard(() async {
      final raw = await _service.completeWorkout(sessionId);
      return WorkoutSummary(
        sessionId: raw['session_id'] as String,
        durationSeconds: _integer(raw['duration_seconds']),
        totalSets: _integer(raw['total_sets']),
        totalVolumeKg: _double(raw['total_volume_kg']) ?? 0,
        newPrCount: _integer(raw['new_pr_count']),
      );
    });
  }

  static WorkoutSessionModel _mapSession(Map<String, dynamic> raw) {
    final exercises =
        (raw['workout_session_exercises'] as List<dynamic>? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(_mapExercise)
            .toList();
    exercises.sort(
      (first, second) => first.sortOrder.compareTo(second.sortOrder),
    );

    return WorkoutSessionModel(
      id: raw['id'] as String,
      title: _decodeLegacyUtf8(raw['title'] as String),
      programName: _decodeLegacyUtf8(
        raw['program_name_snapshot'] as String? ?? '',
      ),
      dayName: _decodeLegacyUtf8(raw['day_name_snapshot'] as String? ?? ''),
      status: raw['status'] as String,
      startedAt: DateTime.parse(raw['started_at'] as String),
      endedAt: switch (raw['ended_at']) {
        final String value => DateTime.parse(value),
        _ => null,
      },
      exercises: exercises,
    );
  }

  static WorkoutExercise _mapExercise(Map<String, dynamic> raw) {
    final sets = (raw['workout_sets'] as List<dynamic>? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(
          (set) => WorkoutSetEntry(
            id: set['id'] as String,
            setNumber: _integer(set['set_number']),
            weightKg: _double(set['weight_kg']),
            reps: _nullableInteger(set['reps']),
            durationSeconds: _nullableInteger(set['duration_seconds']),
            distanceKm: _double(set['distance_km']),
            isCompleted: set['is_completed'] as bool? ?? false,
            completedAt: switch (set['completed_at']) {
              final String value => DateTime.parse(value),
              _ => null,
            },
          ),
        )
        .toList();
    sets.sort((first, second) => first.setNumber.compareTo(second.setNumber));

    return WorkoutExercise(
      id: raw['id'] as String,
      exerciseId: raw['exercise_id'] as String,
      name: _decodeLegacyUtf8(raw['exercise_name_snapshot'] as String),
      exerciseType: raw['exercise_type_snapshot'] as String,
      sortOrder: _integer(raw['sort_order']),
      restSeconds: _integer(raw['rest_seconds']),
      sets: sets,
    );
  }

  static String _decodeLegacyUtf8(String value) {
    if (!value.contains(RegExp(r'[ÃÄÅÂ]'))) return value;
    final bytes = <int>[];
    for (final rune in value.runes) {
      final byte = _windows1252Bytes[rune] ?? (rune <= 0xff ? rune : null);
      if (byte == null) return value;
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

  static double? _double(Object? value) => (value as num?)?.toDouble();
}
