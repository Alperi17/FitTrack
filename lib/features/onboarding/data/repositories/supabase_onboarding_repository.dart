import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/onboarding/data/services/onboarding_service.dart';
import 'package:fittrack/features/onboarding/domain/models/onboarding_input.dart';
import 'package:fittrack/features/onboarding/domain/repositories/onboarding_repository.dart';
import 'package:fittrack/features/onboarding/domain/services/nutrition_target_calculator.dart';

class SupabaseOnboardingRepository extends RepositoryBase
    implements OnboardingRepository {
  const SupabaseOnboardingRepository(this._service);

  final OnboardingService _service;

  @override
  Future<Result<bool>> isCompleted() => guard(_service.isCompleted);

  @override
  Future<Result<void>> complete(OnboardingInput input) {
    return guard(
      () => _service.complete(
        input: input,
        targets: NutritionTargetCalculator.calculate(input),
        now: DateTime.now(),
      ),
    );
  }
}
