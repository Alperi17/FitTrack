import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/profile/domain/models/profile_models.dart';

abstract interface class ProfileRepository {
  Future<Result<ProfileSnapshot>> getProfileSnapshot();

  Future<Result<void>> updateBasicProfile(BasicProfileUpdate input);

  Future<Result<void>> addWeightMeasurement(WeightMeasurementInput input);

  Future<Result<void>> updateTargets(ProfileTargetsUpdate input);
}
