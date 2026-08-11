import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';

abstract interface class ProgressRepository {
  Future<Result<ProgressSummary>> loadProgress(ProgressRange range);

  Future<Result<void>> addWeight(AddWeightInput input);
}
