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
      expect(summary.personalRecordCount, 2);
      expect(summary.dailyCalorieTarget, 2200);
      expect(summary.averageCalories, 400);
      expect(summary.nutritionLoggedDayCount, 2);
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
  });
}

const _rawData = ProgressRawData(
  targets: {'target_weight_kg': 80, 'daily_calorie_target': 2200},
  weightMeasurements: [
    {'id': 'weight-1', 'value': 90, 'measured_at': '2026-07-01T09:00:00Z'},
    {'id': 'weight-2', 'value': 87, 'measured_at': '2026-08-08T09:00:00Z'},
    {'id': 'weight-3', 'value': 86, 'measured_at': '2026-08-11T09:00:00Z'},
  ],
  completedWorkouts: [
    {'id': 'workout-1', 'started_at': '2026-08-10T09:00:00Z'},
    {'id': 'workout-2', 'started_at': '2026-07-20T09:00:00Z'},
  ],
  personalRecords: [
    {'id': 'pr-1'},
    {'id': 'pr-2'},
  ],
  foodEntries: [
    {'entry_date': '2026-08-10', 'calories_snapshot': 200},
    {'entry_date': '2026-08-10', 'calories_snapshot': 300},
    {'entry_date': '2026-08-11', 'calories_snapshot': 300},
  ],
);

const _emptyRawData = ProgressRawData(
  targets: null,
  weightMeasurements: [],
  completedWorkouts: [],
  personalRecords: [],
  foodEntries: [],
);

class _FakeProgressService implements ProgressDataSource {
  _FakeProgressService(this.rawData);

  final ProgressRawData rawData;
  DateTime? lastRangeStart;
  DateTime? lastRangeEnd;
  AddWeightInput? lastWeightInput;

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
}
