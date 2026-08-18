import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/progress/data/repositories/supabase_progress_repository.dart';
import 'package:fittrack/features/progress/data/services/progress_service.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SupabaseProgressRepository', () {
    test('gercek kayitlardan ilerleme ozetini hesaplar', () async {
      final service = _FakeProgressService(_rawData);
      final repository = SupabaseProgressRepository(
        service,
        now: () => DateTime(2026, 8, 11, 18),
      );

      final result = await repository.loadProgress(ProgressRange.sevenDays);

      expect(result, isA<Success<ProgressSummary>>());
      final summary = (result as Success<ProgressSummary>).data;
      expect(summary.currentWeightKg, 86);
      expect(summary.targetWeightKg, 80);
      expect(summary.weightChangeKg, -4);
      expect(summary.remainingWeightKg, 6);
      expect(summary.weightHistory, hasLength(2));
      expect(summary.completedWorkoutsThisWeek, 1);
      expect(summary.totalCompletedWorkouts, 2);
      expect(summary.personalRecordCount, 7);
      expect(summary.dailyCalorieTarget, 2200);
      expect(summary.proteinTargetG, 160);
      expect(summary.carbohydrateTargetG, 250);
      expect(summary.fatTargetG, 70);
      expect(summary.averageCalories, 400);
      expect(summary.nutritionLoggedDayCount, 2);
      expect(summary.workoutHistory, hasLength(1));
      expect(summary.workoutHistory.single.title, 'Çekiş günü');
      expect(summary.workoutHistory.single.durationSeconds, 3600);
      expect(summary.workoutHistory.single.totalSetCount, 2);
      expect(summary.workoutHistory.single.totalVolumeKg, 1200);
      expect(
        summary.workoutHistory.single.exercises.single.name,
        'Lat Pulldown snapshot',
      );
      expect(summary.personalRecords.first.exerciseName, 'Lat Pulldown');
      expect(
        summary.personalRecords.map((record) => record.recordType),
        containsAll([
          'max_weight',
          'max_reps',
          'max_volume',
          'max_duration',
          'max_distance',
          'fastest_time',
          'longest_distance',
        ]),
      );
      expect(summary.nutritionHistory.first.proteinG, 35);
      expect(summary.nutritionHistory.first.carbohydrateG, 60);
      expect(summary.nutritionHistory.first.fatG, 20);
      expect(summary.mainGoal, 'weight_loss');
      expect(summary.trainingLevel, 'beginner');
    });

    test('7 ve 30 gun araliklarini veri kaynagina dogru aktarir', () async {
      final service = _FakeProgressService(_emptyRawData);
      final repository = SupabaseProgressRepository(
        service,
        now: () => DateTime(2026, 8, 11, 18),
      );

      await repository.loadProgress(ProgressRange.sevenDays);
      expect(service.lastRangeStart, DateTime(2026, 8, 5));

      await repository.loadProgress(ProgressRange.thirtyDays);
      expect(service.lastRangeStart, DateTime(2026, 7, 13));
      expect(service.lastRangeEnd, DateTime(2026, 8, 11));
    });

    test('veri yokken sahte deger uretmez', () async {
      final repository = SupabaseProgressRepository(
        _FakeProgressService(_emptyRawData),
        now: () => DateTime(2026, 8, 11),
      );

      final result = await repository.loadProgress(ProgressRange.sevenDays);
      final summary = (result as Success<ProgressSummary>).data;

      expect(summary.isEmpty, isTrue);
      expect(summary.currentWeightKg, isNull);
      expect(summary.averageCalories, isNull);
      expect(summary.weightHistory, isEmpty);
    });

    test('kilo ekleme girdisini veri kaynagina aktarir', () async {
      final service = _FakeProgressService(_emptyRawData);
      final repository = SupabaseProgressRepository(service);
      final input = AddWeightInput(
        valueKg: 82.4,
        measuredAt: DateTime(2026, 8, 10, 12),
      );

      final result = await repository.addWeight(input);

      expect(result, isA<Success<void>>());
      expect(service.lastWeightInput, same(input));
    });

    test(
      'vucut olcumlerini map eder ve son deger ile degisimi hesaplar',
      () async {
        final service = _FakeProgressService(
          _emptyRawData,
          bodyMeasurements: [
            {
              'id': 'waist-2',
              'measurement_type': 'waist',
              'value': 82.5,
              'unit': 'cm',
              'measured_at': '2026-08-11T09:00:00Z',
            },
            {
              'id': 'waist-1',
              'measurement_type': 'waist',
              'value': 85,
              'unit': 'cm',
              'measured_at': '2026-08-06T09:00:00Z',
            },
          ],
        );
        final repository = SupabaseProgressRepository(
          service,
          now: () => DateTime(2026, 8, 11, 18),
        );

        final result = await repository.loadBodyMeasurements(
          BodyMeasurementType.waist,
          ProgressRange.sevenDays,
        );

        final series = (result as Success<BodyMeasurementSeries>).data;
        expect(series.measurements.map((item) => item.id), [
          'waist-1',
          'waist-2',
        ]);
        expect(series.latest?.valueCm, 82.5);
        expect(series.changeCm, -2.5);
        expect(service.lastBodyType, BodyMeasurementType.waist);
        expect(service.lastBodyRangeStart, DateTime(2026, 8, 5));
        expect(service.lastBodyRangeEnd, DateTime(2026, 8, 11));
      },
    );

    test('tek ve bos olcum serilerinde degisim uretmez', () async {
      final service = _FakeProgressService(
        _emptyRawData,
        bodyMeasurements: [
          {
            'id': 'arm-1',
            'measurement_type': 'arm',
            'value': 36,
            'unit': 'cm',
            'measured_at': '2026-08-10T09:00:00Z',
          },
        ],
      );
      final repository = SupabaseProgressRepository(
        service,
        now: () => DateTime(2026, 8, 11, 18),
      );

      final single = await repository.loadBodyMeasurements(
        BodyMeasurementType.arm,
        ProgressRange.thirtyDays,
      );
      expect((single as Success<BodyMeasurementSeries>).data.changeCm, isNull);
      expect(service.lastBodyRangeStart, DateTime(2026, 7, 13));
      expect(service.lastBodyRangeEnd, DateTime(2026, 8, 11));

      service.bodyMeasurements = [];
      final empty = await repository.loadBodyMeasurements(
        BodyMeasurementType.arm,
        ProgressRange.thirtyDays,
      );
      expect((empty as Success<BodyMeasurementSeries>).data.latest, isNull);
    });

    test('vucut olcumu ekleme girdisini veri kaynagina aktarir', () async {
      final service = _FakeProgressService(_emptyRawData);
      final repository = SupabaseProgressRepository(service);
      final input = AddBodyMeasurementInput(
        type: BodyMeasurementType.hip,
        valueCm: 98.25,
        measuredAt: DateTime(2026, 8, 10, 12),
      );

      final result = await repository.addBodyMeasurement(input);

      expect(result, isA<Success<void>>());
      expect(service.lastBodyInput, same(input));
    });

    test('tum tipler whitelist degeri ve cm payload uretir', () {
      const expected = ['waist', 'chest', 'arm', 'hip', 'leg'];

      for (var index = 0; index < BodyMeasurementType.values.length; index++) {
        final type = BodyMeasurementType.values[index];
        final payload = bodyMeasurementInsertPayload(
          'user-1',
          AddBodyMeasurementInput(
            type: type,
            valueCm: 42.25,
            measuredAt: DateTime.utc(2026, 8, 10, 12),
          ),
        );

        expect(payload['measurement_type'], expected[index]);
        expect(payload['unit'], 'cm');
        expect(payload['value'], 42.25);
        expect(payload['user_id'], 'user-1');
      }
    });
  });
}

const _rawData = ProgressRawData(
  targets: {
    'main_goal': 'weight_loss',
    'training_level': 'beginner',
    'target_weight_kg': 80,
    'daily_calorie_target': 2200,
    'protein_target_g': 160,
    'carbohydrate_target_g': 250,
    'fat_target_g': 70,
  },
  weightMeasurements: [
    {'id': 'weight-1', 'value': 90, 'measured_at': '2026-07-01T09:00:00Z'},
    {'id': 'weight-2', 'value': 87, 'measured_at': '2026-08-08T09:00:00Z'},
    {'id': 'weight-3', 'value': 86, 'measured_at': '2026-08-11T09:00:00Z'},
  ],
  completedWorkouts: [
    {'id': 'workout-1', 'started_at': '2026-08-10T09:00:00Z'},
    {'id': 'workout-2', 'started_at': '2026-07-20T09:00:00Z'},
  ],
  workoutHistory: [
    {
      'id': 'workout-1',
      'title': 'Çekiş günü',
      'program_name_snapshot': 'Push Pull Legs',
      'day_name_snapshot': 'Gün 2',
      'status': 'completed',
      'started_at': '2026-08-10T09:00:00Z',
      'ended_at': '2026-08-10T10:00:00Z',
      'workout_session_exercises': [
        {
          'id': 'session-exercise-1',
          'exercise_name_snapshot': 'Lat Pulldown snapshot',
          'exercise_type_snapshot': 'strength',
          'sort_order': 1,
          'workout_sets': [
            {
              'id': 'set-2',
              'set_number': 2,
              'weight_kg': 50,
              'reps': 10,
              'duration_seconds': null,
              'distance_km': null,
              'is_completed': true,
            },
            {
              'id': 'set-1',
              'set_number': 1,
              'weight_kg': 70,
              'reps': 10,
              'duration_seconds': null,
              'distance_km': null,
              'is_completed': true,
            },
            {
              'id': 'set-incomplete',
              'set_number': 3,
              'weight_kg': 80,
              'reps': 10,
              'duration_seconds': null,
              'distance_km': null,
              'is_completed': false,
            },
          ],
        },
      ],
    },
  ],
  personalRecords: [
    {
      'id': 'pr-1',
      'record_type': 'max_weight',
      'value': 70,
      'unit': 'kg',
      'achieved_at': '2026-08-10T10:00:00Z',
      'exercise': {'name': 'Lat Pulldown'},
    },
    {
      'id': 'pr-2',
      'record_type': 'max_reps',
      'value': 14,
      'unit': 'reps',
      'achieved_at': '2026-08-10T10:00:00Z',
      'exercise': {'name': 'Lat Pulldown'},
    },
    {
      'id': 'pr-3',
      'record_type': 'max_volume',
      'value': 1200,
      'unit': 'kg',
      'achieved_at': '2026-08-10T10:00:00Z',
      'exercise': {'name': 'Lat Pulldown'},
    },
    {
      'id': 'pr-4',
      'record_type': 'max_duration',
      'value': 600,
      'unit': 'seconds',
      'achieved_at': '2026-08-10T10:00:00Z',
      'exercise': {'name': 'Koşu Bandı'},
    },
    {
      'id': 'pr-5',
      'record_type': 'max_distance',
      'value': 5,
      'unit': 'km',
      'achieved_at': '2026-08-10T10:00:00Z',
      'exercise': {'name': 'Koşu Bandı'},
    },
    {
      'id': 'pr-6',
      'record_type': 'fastest_time',
      'value': 1200,
      'unit': 'seconds',
      'achieved_at': '2026-08-10T10:00:00Z',
      'exercise': {'name': 'Koşu Bandı'},
    },
    {
      'id': 'pr-7',
      'record_type': 'longest_distance',
      'value': 10,
      'unit': 'km',
      'achieved_at': '2026-08-10T10:00:00Z',
      'exercise': {'name': 'Koşu Bandı'},
    },
  ],
  foodEntries: [
    {
      'entry_date': '2026-08-10',
      'calories_snapshot': 200,
      'protein_g_snapshot': 15,
      'carbohydrate_g_snapshot': 20,
      'fat_g_snapshot': 8,
    },
    {
      'entry_date': '2026-08-10',
      'calories_snapshot': 300,
      'protein_g_snapshot': 20,
      'carbohydrate_g_snapshot': 40,
      'fat_g_snapshot': 12,
    },
    {
      'entry_date': '2026-08-11',
      'calories_snapshot': 300,
      'protein_g_snapshot': 25,
      'carbohydrate_g_snapshot': 30,
      'fat_g_snapshot': 10,
    },
  ],
);

const _emptyRawData = ProgressRawData(
  targets: null,
  weightMeasurements: [],
  completedWorkouts: [],
  workoutHistory: [],
  personalRecords: [],
  foodEntries: [],
);

class _FakeProgressService implements ProgressDataSource {
  _FakeProgressService(this.rawData, {this.bodyMeasurements = const []});

  final ProgressRawData rawData;
  DateTime? lastRangeStart;
  DateTime? lastRangeEnd;
  AddWeightInput? lastWeightInput;
  List<Map<String, dynamic>> bodyMeasurements;
  BodyMeasurementType? lastBodyType;
  DateTime? lastBodyRangeStart;
  DateTime? lastBodyRangeEnd;
  AddBodyMeasurementInput? lastBodyInput;

  @override
  Future<void> addBodyMeasurement(AddBodyMeasurementInput input) async {
    lastBodyInput = input;
  }

  @override
  Future<void> addWeight(AddWeightInput input) async {
    lastWeightInput = input;
  }

  @override
  Future<ProgressRawData> loadProgress({
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    lastRangeStart = rangeStart;
    lastRangeEnd = rangeEnd;
    return rawData;
  }

  @override
  Future<List<Map<String, dynamic>>> loadBodyMeasurements({
    required BodyMeasurementType type,
    required DateTime rangeStart,
    required DateTime rangeEnd,
  }) async {
    lastBodyType = type;
    lastBodyRangeStart = rangeStart;
    lastBodyRangeEnd = rangeEnd;
    return bodyMeasurements;
  }
}
