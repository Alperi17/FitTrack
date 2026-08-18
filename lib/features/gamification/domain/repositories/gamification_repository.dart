import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';

abstract interface class GamificationRepository {
  Future<Result<GamificationSummary>> loadGamification();
}
