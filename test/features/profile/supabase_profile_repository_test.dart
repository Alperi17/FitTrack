import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/profile/data/repositories/supabase_profile_repository.dart';
import 'package:fittrack/features/profile/data/services/profile_service.dart';
import 'package:fittrack/features/profile/domain/models/profile_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SupabaseProfileRepository', () {
    test(
      'profile, targets ve son kilo kaydini snapshot modeline map eder',
      () async {
        final repository = SupabaseProfileRepository(_FakeProfileService(_raw));

        final result = await repository.getProfileSnapshot();

        expect(result, isA<Success<ProfileSnapshot>>());
        final profile = (result as Success<ProfileSnapshot>).data;
        expect(profile.email, 'alper@example.com');
        expect(profile.displayName, 'Alper');
        expect(profile.birthDate, DateTime(1998, 5, 12));
        expect(profile.heightCm, 180.5);
        expect(profile.currentWeightKg, 82.4);
        expect(profile.targetWeightKg, 78);
        expect(profile.dailyCalorieTarget, 2400);
        expect(profile.calorieTargetIsManual, isTrue);
        expect(profile.macroTargetsAreManual, isTrue);
      },
    );

    test('nullable profile ve target alanlarini korur', () async {
      final repository = SupabaseProfileRepository(
        _FakeProfileService(
          const ProfileRawData(
            email: null,
            profile: null,
            targets: null,
            latestWeight: null,
          ),
        ),
      );

      final result = await repository.getProfileSnapshot();
      final profile = (result as Success<ProfileSnapshot>).data;

      expect(profile.displayName, isNull);
      expect(profile.currentWeightKg, isNull);
      expect(profile.dailyCalorieTarget, isNull);
      expect(profile.waterTargetMl, 2500);
      expect(profile.calorieTargetIsManual, isFalse);
    });

    test('service hatasini Result failure olarak aktarir', () async {
      final repository = SupabaseProfileRepository(
        _FakeProfileService(_raw, shouldFail: true),
      );

      final result = await repository.getProfileSnapshot();

      expect(result, isA<Failure<ProfileSnapshot>>());
    });

    test('basic profile update girdisini service katmanina aktarir', () async {
      final service = _FakeProfileService(_raw);
      final repository = SupabaseProfileRepository(service);
      final input = BasicProfileUpdate(
        displayName: 'Alper',
        gender: 'male',
        birthDate: DateTime(1998, 5, 12),
        heightCm: 180,
      );

      final result = await repository.updateBasicProfile(input);

      expect(result, isA<Success<void>>());
      expect(service.basicUpdate, same(input));
    });

    test('manual target flaglerini ve hedef payloadini korur', () async {
      final service = _FakeProfileService(_raw);
      final repository = SupabaseProfileRepository(service);
      const input = ProfileTargetsUpdate(
        targetWeightKg: 78,
        mainGoal: 'muscle_gain',
        trainingLevel: 'intermediate',
        weeklyTrainingFrequency: 4,
        dailyActivityLevel: 'moderately_active',
        dailyCalorieTarget: 2500,
        proteinTargetG: 170,
        carbohydrateTargetG: 300,
        fatTargetG: 75,
        waterTargetMl: 3000,
        calorieTargetIsManual: true,
        macroTargetsAreManual: true,
      );

      final result = await repository.updateTargets(input);

      expect(result, isA<Success<void>>());
      expect(service.targetsUpdate, same(input));
      expect(service.targetsUpdate!.calorieTargetIsManual, isTrue);
      expect(service.targetsUpdate!.macroTargetsAreManual, isTrue);
    });

    test('kilo ekleme yeni measurement girdisini aynen aktarir', () async {
      final service = _FakeProfileService(_raw);
      final repository = SupabaseProfileRepository(service);
      final first = WeightMeasurementInput(
        valueKg: 82.2,
        measuredAt: DateTime(2026, 8, 17, 9),
      );
      final second = WeightMeasurementInput(
        valueKg: 81.9,
        measuredAt: DateTime(2026, 8, 17, 18),
      );

      await repository.addWeightMeasurement(first);
      await repository.addWeightMeasurement(second);

      expect(service.weights, [first, second]);
    });

    test('DB sinirlarini asan payload service katmanina ulasmaz', () async {
      final service = _FakeProfileService(_raw);
      final repository = SupabaseProfileRepository(service);

      final result = await repository.addWeightMeasurement(
        WeightMeasurementInput(valueKg: 501, measuredAt: DateTime.now()),
      );

      expect(result, isA<Failure<void>>());
      expect(service.weights, isEmpty);
    });
  });
}

const _raw = ProfileRawData(
  email: 'alper@example.com',
  profile: {
    'display_name': 'Alper',
    'gender': 'male',
    'birth_date': '1998-05-12',
    'height_cm': 180.5,
  },
  targets: {
    'target_weight_kg': 78,
    'main_goal': 'muscle_gain',
    'training_level': 'intermediate',
    'weekly_training_frequency': 4,
    'daily_activity_level': 'moderately_active',
    'daily_calorie_target': 2400,
    'protein_target_g': 170,
    'carbohydrate_target_g': 280,
    'fat_target_g': 70,
    'water_target_ml': 3000,
    'calorie_target_is_manual': true,
    'macro_targets_are_manual': true,
  },
  latestWeight: {'value': 82.4, 'measured_at': '2026-08-17T09:00:00Z'},
);

class _FakeProfileService implements ProfileDataSource {
  _FakeProfileService(this.raw, {this.shouldFail = false});

  final ProfileRawData raw;
  final bool shouldFail;
  BasicProfileUpdate? basicUpdate;
  ProfileTargetsUpdate? targetsUpdate;
  final weights = <WeightMeasurementInput>[];

  @override
  Future<ProfileRawData> getProfileSnapshot() async {
    if (shouldFail) throw StateError('profile load failed');
    return raw;
  }

  @override
  Future<void> updateBasicProfile(BasicProfileUpdate input) async {
    basicUpdate = input;
  }

  @override
  Future<void> addWeightMeasurement(WeightMeasurementInput input) async {
    weights.add(input);
  }

  @override
  Future<void> updateTargets(ProfileTargetsUpdate input) async {
    targetsUpdate = input;
  }
}
