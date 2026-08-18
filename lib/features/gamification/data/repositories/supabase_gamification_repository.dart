import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/gamification/data/services/gamification_service.dart';
import 'package:fittrack/features/gamification/domain/gamification_calculator.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:fittrack/features/gamification/domain/repositories/gamification_repository.dart';

class SupabaseGamificationRepository extends RepositoryBase
    implements GamificationRepository {
  SupabaseGamificationRepository(
    this._service, {
    this._calculator = const GamificationCalculator(),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final GamificationDataSource _service;
  final GamificationCalculator _calculator;
  final DateTime Function() _now;

  @override
  Future<Result<GamificationSummary>> loadGamification() {
    return guard(() async {
      final raw = await _service.loadGamification();
      return _calculator.calculate(
        completedWorkoutCount: raw.completedWorkoutCount,
        completedWorkoutDates: raw.completedWorkouts.map((row) {
          final timestamp = row['ended_at'] ?? row['started_at'];
          if (timestamp is! String) {
            throw const FormatException('Geçersiz antrenman tarihi.');
          }
          return DateTime.parse(timestamp).toLocal();
        }),
        foodEntryDates: raw.foodEntries.map((row) {
          final date = row['entry_date'];
          if (date is! String) {
            throw const FormatException('Geçersiz beslenme tarihi.');
          }
          return DateTime.parse(date);
        }),
        waterEntries: raw.waterEntries.map((row) {
          final date = row['entry_date'];
          final amount = row['amount_ml'];
          if (date is! String || amount is! num) {
            throw const FormatException('Geçersiz su kaydı.');
          }
          return WaterEntrySnapshot(
            date: DateTime.parse(date),
            amountMl: amount.toInt(),
          );
        }),
        bodyMeasurementTypes: raw.bodyMeasurements.map((row) {
          final type = row['measurement_type'];
          if (type is! String) {
            throw const FormatException('Geçersiz vücut ölçümü tipi.');
          }
          return type;
        }),
        now: _now(),
      );
    });
  }
}
