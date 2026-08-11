import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/onboarding/domain/models/onboarding_input.dart';

abstract interface class OnboardingRepository {
  Future<Result<bool>> isCompleted();

  Future<Result<void>> complete(OnboardingInput input);
}
