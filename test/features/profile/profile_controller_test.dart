import 'dart:async';

import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/dashboard/domain/models/dashboard_summary.dart';
import 'package:fittrack/features/dashboard/presentation/providers/dashboard_providers.dart';
import 'package:fittrack/features/nutrition/domain/models/nutrition_models.dart';
import 'package:fittrack/features/nutrition/presentation/providers/nutrition_providers.dart';
import 'package:fittrack/features/profile/domain/models/profile_models.dart';
import 'package:fittrack/features/profile/domain/repositories/profile_repository.dart';
import 'package:fittrack/features/profile/presentation/controllers/profile_controller.dart';
import 'package:fittrack/features/profile/presentation/providers/profile_providers.dart';
import 'package:fittrack/features/programs/domain/models/training_program.dart';
import 'package:fittrack/features/programs/presentation/providers/program_providers.dart';
import 'package:fittrack/features/progress/domain/models/progress_models.dart';
import 'package:fittrack/features/progress/presentation/providers/progress_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('basarili mutation profile snapshot verisini yeniler', () async {
    final repository = _FakeProfileRepository();
    final container = ProviderContainer(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      profileSnapshotProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);
    await container.read(profileSnapshotProvider.future);
    await container.read(profileControllerProvider.future);

    final saved = await container
        .read(profileControllerProvider.notifier)
        .updateBasicProfile(_basicUpdate);
    await container.pump();
    await container.read(profileSnapshotProvider.future);

    expect(saved, isTrue);
    expect(repository.basicUpdates, 1);
    expect(repository.loads, 2);
  });

  test('loading sirasinda ikinci mutation engellenir', () async {
    final repository = _FakeProfileRepository(delayMutations: true);
    final container = ProviderContainer(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(profileControllerProvider.future);
    final controller = container.read(profileControllerProvider.notifier);

    final first = controller.addWeightMeasurement(_weightInput);
    await container.pump();
    final second = await controller.addWeightMeasurement(_weightInput);

    expect(second, isFalse);
    expect(repository.weightAdds, 1);
    repository.completeMutation();
    expect(await first, isTrue);
  });

  test('repository hatasi controller error stateine aktarilir', () async {
    final repository = _FakeProfileRepository(failMutations: true);
    final container = ProviderContainer(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);
    await container.read(profileControllerProvider.future);

    final saved = await container
        .read(profileControllerProvider.notifier)
        .updateTargets(_targetsUpdate);

    expect(saved, isFalse);
    expect(container.read(profileControllerProvider).hasError, isTrue);
  });

  test('target update bagimli tum read providerlarini yeniler', () async {
    final repository = _FakeProfileRepository();
    var dashboardLoads = 0;
    var nutritionLoads = 0;
    var progressLoads = 0;
    var programLoads = 0;
    final container = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(repository),
        dashboardSummaryProvider.overrideWith((ref) async {
          dashboardLoads++;
          return _dashboard;
        }),
        nutritionDayProvider.overrideWith((ref) async {
          nutritionLoads++;
          return _nutritionDay;
        }),
        progressSummaryProvider.overrideWith((ref) async {
          progressLoads++;
          return _progress;
        }),
        programCatalogProvider.overrideWith((ref) async {
          programLoads++;
          return const <TrainingProgram>[];
        }),
      ],
    );
    addTearDown(container.dispose);
    final subscriptions = [
      container.listen(profileSnapshotProvider, (previous, next) {}),
      container.listen(dashboardSummaryProvider, (previous, next) {}),
      container.listen(nutritionDayProvider, (previous, next) {}),
      container.listen(progressSummaryProvider, (previous, next) {}),
      container.listen(programCatalogProvider, (previous, next) {}),
    ];
    addTearDown(() {
      for (final subscription in subscriptions) {
        subscription.close();
      }
    });
    await Future.wait([
      container.read(profileSnapshotProvider.future),
      container.read(dashboardSummaryProvider.future),
      container.read(nutritionDayProvider.future),
      container.read(progressSummaryProvider.future),
      container.read(programCatalogProvider.future),
    ]);
    await container.read(profileControllerProvider.future);

    expect(
      await container
          .read(profileControllerProvider.notifier)
          .updateTargets(_targetsUpdate),
      isTrue,
    );
    await container.pump();
    await Future.wait([
      container.read(profileSnapshotProvider.future),
      container.read(dashboardSummaryProvider.future),
      container.read(nutritionDayProvider.future),
      container.read(progressSummaryProvider.future),
      container.read(programCatalogProvider.future),
    ]);

    expect(repository.loads, 2);
    expect(dashboardLoads, 2);
    expect(nutritionLoads, 2);
    expect(progressLoads, 2);
    expect(programLoads, 2);
  });
}

const _snapshot = ProfileSnapshot(
  email: 'alper@example.com',
  displayName: 'Alper',
  gender: 'male',
  birthDate: null,
  heightCm: 180,
  currentWeightKg: 82,
  targetWeightKg: 78,
  mainGoal: 'muscle_gain',
  trainingLevel: 'intermediate',
  weeklyTrainingFrequency: 4,
  dailyActivityLevel: 'moderately_active',
  dailyCalorieTarget: 2400,
  proteinTargetG: 170,
  carbohydrateTargetG: 280,
  fatTargetG: 70,
  waterTargetMl: 3000,
  calorieTargetIsManual: true,
  macroTargetsAreManual: true,
);

const _dashboard = DashboardSummary(
  displayName: 'Alper',
  calorieTarget: 2400,
  consumedCalories: 0,
  proteinTarget: 170,
  consumedProtein: 0,
  carbohydrateTarget: 280,
  consumedCarbohydrate: 0,
  fatTarget: 70,
  consumedFat: 0,
  waterTargetMl: 3000,
  consumedWaterMl: 0,
  todayWorkoutProgramDayId: null,
  todayWorkoutTitle: null,
  todayWorkoutExerciseCount: 0,
  currentWeightKg: 82,
  targetWeightKg: 78,
  completedWorkoutsThisWeek: 0,
);

final _nutritionDay = NutritionDay(
  date: DateTime(2026, 8, 17),
  targets: const NutritionTargets(
    calories: 2400,
    proteinG: 170,
    carbohydrateG: 280,
    fatG: 70,
  ),
  meals: const [],
);

const _progress = ProgressSummary(
  range: ProgressRange.sevenDays,
  currentWeightKg: 82,
  targetWeightKg: 78,
  weightChangeKg: 0,
  remainingWeightKg: 4,
  completedWorkoutsThisWeek: 0,
  totalCompletedWorkouts: 0,
  personalRecordCount: 0,
  dailyCalorieTarget: 2400,
  proteinTargetG: 170,
  carbohydrateTargetG: 280,
  fatTargetG: 70,
  averageCalories: null,
  nutritionLoggedDayCount: 0,
  weightHistory: [],
  workoutHistory: [],
  personalRecords: [],
  nutritionHistory: [],
);

final _basicUpdate = BasicProfileUpdate(
  displayName: 'Alper',
  gender: 'male',
  birthDate: DateTime(1998, 5, 12),
  heightCm: 180,
);

final _weightInput = WeightMeasurementInput(
  valueKg: 82,
  measuredAt: DateTime(2026, 8, 17),
);

const _targetsUpdate = ProfileTargetsUpdate(
  targetWeightKg: 78,
  mainGoal: 'muscle_gain',
  trainingLevel: 'intermediate',
  weeklyTrainingFrequency: 4,
  dailyActivityLevel: 'moderately_active',
  dailyCalorieTarget: 2400,
  proteinTargetG: 170,
  carbohydrateTargetG: 280,
  fatTargetG: 70,
  waterTargetMl: 3000,
  calorieTargetIsManual: true,
  macroTargetsAreManual: true,
);

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({
    this.delayMutations = false,
    this.failMutations = false,
  });

  final bool delayMutations;
  final bool failMutations;
  Completer<Result<void>>? _mutation;
  var loads = 0;
  var basicUpdates = 0;
  var weightAdds = 0;

  @override
  Future<Result<ProfileSnapshot>> getProfileSnapshot() async {
    loads++;
    return const Success(_snapshot);
  }

  @override
  Future<Result<void>> updateBasicProfile(BasicProfileUpdate input) {
    basicUpdates++;
    return _result();
  }

  @override
  Future<Result<void>> addWeightMeasurement(WeightMeasurementInput input) {
    weightAdds++;
    return _result();
  }

  @override
  Future<Result<void>> updateTargets(ProfileTargetsUpdate input) => _result();

  Future<Result<void>> _result() {
    if (failMutations) {
      return Future.value(
        const Failure(DatabaseException('Kaydedilemedi.', code: 'test_error')),
      );
    }
    if (!delayMutations) return Future.value(const Success(null));
    _mutation = Completer<Result<void>>();
    return _mutation!.future;
  }

  void completeMutation() => _mutation?.complete(const Success(null));
}
