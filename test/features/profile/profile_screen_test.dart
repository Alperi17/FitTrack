import 'dart:async';

import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/profile/domain/models/profile_models.dart';
import 'package:fittrack/features/profile/domain/repositories/profile_repository.dart';
import 'package:fittrack/features/profile/presentation/providers/profile_providers.dart';
import 'package:fittrack/features/profile/presentation/screens/profile_screen.dart';
import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('loading state gösterilir', (tester) async {
    await _pump(tester, profileOverride: const AsyncLoading(), settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('success state ve profil header gösterilir', (tester) async {
    await _pump(tester);

    expect(find.byKey(const Key('profile-success-view')), findsOneWidget);
    expect(find.text('Alper Yılmaz'), findsWidgets);
    expect(find.text('AY'), findsOneWidget);
    expect(find.text('alper@example.com'), findsWidgets);
  });

  testWidgets('error state gösterilir', (tester) async {
    await _pump(
      tester,
      profileOverride: AsyncError(
        StateError('load failed'),
        StackTrace.current,
      ),
    );

    expect(find.text('Profil bilgileri yüklenemedi.'), findsOneWidget);
    expect(find.text('Tekrar dene'), findsOneWidget);
  });

  testWidgets('retry profile verisini yeniden yükler', (tester) async {
    final repository = _FakeProfileRepository(failLoads: true);
    await _pump(tester, repository: repository);
    expect(find.text('Profil bilgileri yüklenemedi.'), findsOneWidget);

    repository.failLoads = false;
    await tester.tap(find.text('Tekrar dene'));
    await tester.pumpAndSettle();

    expect(repository.loads, greaterThanOrEqualTo(2));
    expect(find.byKey(const Key('profile-success-view')), findsOneWidget);
  });

  testWidgets('nullable alanlar güvenli placeholder gösterir', (tester) async {
    await _pump(
      tester,
      repository: _FakeProfileRepository(profile: _nullableProfile),
    );

    expect(find.text('FitTrack kullanıcısı'), findsOneWidget);
    expect(find.text('FT'), findsOneWidget);
    expect(find.text('Belirtilmedi'), findsWidgets);
    expect(find.text('Henüz eklenmedi'), findsWidgets);
  });

  testWidgets('kişisel profil değerleri render edilir', (tester) async {
    await _pump(tester);

    expect(find.text('Erkek'), findsOneWidget);
    expect(find.text('180 cm'), findsOneWidget);
    expect(find.text('82.4 kg'), findsOneWidget);
    expect(find.text('78 kg'), findsOneWidget);
    expect(find.textContaining('1998'), findsOneWidget);
  });

  testWidgets('hedef değerleri render edilir', (tester) async {
    await _pump(tester);
    await tester.scrollUntilVisible(find.text('Kas kazanmak'), 300);

    expect(find.text('Kas kazanmak'), findsOneWidget);
    expect(find.text('Orta'), findsOneWidget);
    expect(find.text('4 gün'), findsOneWidget);
    expect(find.text('2400 kcal'), findsOneWidget);
    expect(find.text('3000 ml'), findsOneWidget);
  });

  testWidgets('kişisel düzenleme formu açılır', (tester) async {
    await _openBasicSheet(tester);

    expect(find.text('Kişisel bilgileri düzenle'), findsOneWidget);
    expect(find.byKey(const Key('profile-name-field')), findsOneWidget);
    expect(find.byKey(const Key('profile-birth-date-field')), findsOneWidget);
  });

  testWidgets('kişisel form isim validation uygular', (tester) async {
    await _openBasicSheet(tester);
    await tester.enterText(find.byKey(const Key('profile-name-field')), 'A');
    await tester.tap(find.byKey(const Key('save-basic-profile')));
    await tester.pump();

    expect(find.text('En az 2 karakter girin.'), findsOneWidget);
  });

  testWidgets('kişisel form doğru update payload üretir', (tester) async {
    final repository = _FakeProfileRepository();
    await _openBasicSheet(tester, repository: repository);
    await tester.enterText(
      find.byKey(const Key('profile-name-field')),
      'Alper Demir',
    );

    await tester.tap(find.byKey(const Key('save-basic-profile')));
    await tester.pumpAndSettle();

    expect(repository.basicUpdates, 1);
    expect(repository.lastBasicUpdate?.displayName, 'Alper Demir');
    expect(repository.lastBasicUpdate?.gender, 'male');
    expect(repository.lastBasicUpdate?.heightCm, 180);
  });

  testWidgets('kişisel form iki ondalıklı boy değerini korur', (tester) async {
    final repository = _FakeProfileRepository(
      profile: _profile(heightCm: 178.32),
    );
    await _openBasicSheet(tester, repository: repository);

    await tester.tap(find.byKey(const Key('save-basic-profile')));
    await tester.pumpAndSettle();

    expect(repository.lastBasicUpdate?.heightCm, 178.32);
  });

  testWidgets('kilo güncelleme formu açılır', (tester) async {
    await _openWeightSheet(tester);

    expect(find.text('Kilo güncelle'), findsWidgets);
    expect(find.byKey(const Key('profile-weight-field')), findsOneWidget);
  });

  testWidgets('kilo formu 20–500 validation uygular', (tester) async {
    await _openWeightSheet(tester);
    await tester.enterText(
      find.byKey(const Key('profile-weight-field')),
      '501',
    );
    await tester.tap(find.byKey(const Key('save-profile-weight')));
    await tester.pump();

    expect(find.text('20 - 500'), findsOneWidget);
  });

  testWidgets('kilo formu yeni measurement payload üretir', (tester) async {
    final repository = _FakeProfileRepository();
    await _openWeightSheet(tester, repository: repository);
    await tester.enterText(
      find.byKey(const Key('profile-weight-field')),
      '81,7',
    );

    await tester.tap(find.byKey(const Key('save-profile-weight')));
    await tester.pumpAndSettle();

    expect(repository.weightAdds, 1);
    expect(repository.lastWeight?.valueKg, 81.7);
  });

  testWidgets('kilo formu iki ondalıklı mevcut değeri korur', (tester) async {
    final repository = _FakeProfileRepository(
      profile: _profile(currentWeightKg: 82.35),
    );
    await _openWeightSheet(tester, repository: repository);

    await tester.tap(find.byKey(const Key('save-profile-weight')));
    await tester.pumpAndSettle();

    expect(repository.lastWeight?.valueKg, 82.35);
  });

  testWidgets('hedef düzenleme formu açılır', (tester) async {
    await _openTargetsSheet(tester);

    expect(find.text('Hedefleri düzenle'), findsOneWidget);
    expect(find.byKey(const Key('profile-goal-field')), findsOneWidget);
    expect(find.byKey(const Key('profile-level-field')), findsOneWidget);
  });

  testWidgets('hedef enum seçimi DB değerine map edilir', (tester) async {
    final repository = _FakeProfileRepository();
    await _openTargetsSheet(tester, repository: repository);
    await tester.tap(find.byKey(const Key('profile-goal-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Kilo vermek').last);
    await tester.pumpAndSettle();
    await _saveTargets(tester);

    expect(repository.lastTargets?.mainGoal, 'weight_loss');
    expect(repository.lastTargets?.trainingLevel, 'intermediate');
    expect(repository.lastTargets?.dailyActivityLevel, 'moderately_active');
  });

  testWidgets('kalori değişince manual calorie flag true olur', (tester) async {
    final repository = _FakeProfileRepository();
    await _openTargetsSheet(tester, repository: repository);
    await tester.enterText(
      find.byKey(const Key('profile-calorie-field')),
      '2500',
    );
    await _saveTargets(tester);

    expect(repository.lastTargets?.calorieTargetIsManual, isTrue);
    expect(repository.lastTargets?.macroTargetsAreManual, isFalse);
  });

  testWidgets('makro değişince manual macro flag true olur', (tester) async {
    final repository = _FakeProfileRepository();
    await _openTargetsSheet(tester, repository: repository);
    await tester.enterText(
      find.byKey(const Key('profile-protein-field')),
      '180',
    );
    await _saveTargets(tester);

    expect(repository.lastTargets?.macroTargetsAreManual, isTrue);
    expect(repository.lastTargets?.calorieTargetIsManual, isFalse);
  });

  testWidgets('iki ondalıklı makro ve hedef kilo değişmeden korunur', (
    tester,
  ) async {
    final repository = _FakeProfileRepository(
      profile: _profile(
        targetWeightKg: 75.25,
        proteinTargetG: 148.32,
        carbohydrateTargetG: 231.47,
        fatTargetG: 61.26,
        macroManual: false,
      ),
    );
    await _openTargetsSheet(tester, repository: repository);
    await _saveTargets(tester);

    expect(repository.lastTargets?.targetWeightKg, 75.25);
    expect(repository.lastTargets?.proteinTargetG, 148.32);
    expect(repository.lastTargets?.carbohydrateTargetG, 231.47);
    expect(repository.lastTargets?.fatTargetG, 61.26);
    expect(repository.lastTargets?.macroTargetsAreManual, isFalse);
  });

  testWidgets('iki ondalıklı gerçek makro değişikliği aynen gönderilir', (
    tester,
  ) async {
    final repository = _FakeProfileRepository();
    await _openTargetsSheet(tester, repository: repository);
    await tester.enterText(
      find.byKey(const Key('profile-protein-field')),
      '149,27',
    );
    await _saveTargets(tester);

    expect(repository.lastTargets?.proteinTargetG, 149.27);
    expect(repository.lastTargets?.macroTargetsAreManual, isTrue);
  });

  testWidgets('değerler değişmezse mevcut manual flagler korunur', (
    tester,
  ) async {
    final repository = _FakeProfileRepository(
      profile: _profile(calorieManual: true, macroManual: false),
    );
    await _openTargetsSheet(tester, repository: repository);
    await _saveTargets(tester);

    expect(repository.lastTargets?.calorieTargetIsManual, isTrue);
    expect(repository.lastTargets?.macroTargetsAreManual, isFalse);
  });

  testWidgets('mutation loading ikinci submiti engeller', (tester) async {
    final repository = _FakeProfileRepository(delayMutations: true);
    await _openWeightSheet(tester, repository: repository);
    final save = find.byKey(const Key('save-profile-weight'));

    await tester.tap(save);
    await tester.pump();
    await tester.tap(save, warnIfMissed: false);
    await tester.pump();

    expect(repository.weightAdds, 1);
    expect(tester.widget<FilledButton>(save).onPressed, isNull);
    repository.completeMutation();
    await tester.pumpAndSettle();
  });

  testWidgets('mutation hatası formu kapatmaz', (tester) async {
    final repository = _FakeProfileRepository(failMutations: true);
    await _openWeightSheet(tester, repository: repository);

    await tester.tap(find.byKey(const Key('save-profile-weight')));
    await tester.pumpAndSettle();

    expect(
      find.text('Değişiklikler kaydedilemedi. Lütfen tekrar deneyin.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('profile-weight-field')), findsOneWidget);
  });

  testWidgets('başarılı mutation profile providerı yeniler', (tester) async {
    final repository = _FakeProfileRepository();
    await _openBasicSheet(tester, repository: repository);
    await tester.enterText(
      find.byKey(const Key('profile-name-field')),
      'Yeni Ad',
    );

    await tester.tap(find.byKey(const Key('save-basic-profile')));
    await tester.pumpAndSettle();

    expect(repository.loads, 2);
    expect(find.text('Yeni Ad'), findsWidgets);
  });

  testWidgets('logout mevcut callback üzerinden çalışır', (tester) async {
    var signOuts = 0;
    await _pump(tester, onSignOut: () => signOuts++);
    await tester.scrollUntilVisible(
      find.byKey(const Key('profile-sign-out')),
      500,
    );

    await tester.tap(find.byKey(const Key('profile-sign-out')));
    await tester.pump();

    expect(signOuts, 1);
  });
}

Future<void> _pump(
  WidgetTester tester, {
  _FakeProfileRepository? repository,
  AsyncValue<ProfileSnapshot>? profileOverride,
  VoidCallback? onSignOut,
  bool settle = true,
}) async {
  final profileRepository = repository ?? _FakeProfileRepository();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(profileRepository),
        if (profileOverride != null)
          profileSnapshotProvider.overrideWithValue(profileOverride),
      ],
      child: MaterialApp(
        locale: const Locale('tr'),
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: ProfileScreen(onSignOut: onSignOut)),
      ),
    ),
  );
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump();
  }
}

Future<void> _openBasicSheet(
  WidgetTester tester, {
  _FakeProfileRepository? repository,
}) async {
  await _pump(tester, repository: repository);
  await tester.tap(find.byKey(const Key('edit-basic-profile')));
  await tester.pumpAndSettle();
}

Future<void> _openWeightSheet(
  WidgetTester tester, {
  _FakeProfileRepository? repository,
}) async {
  await _pump(tester, repository: repository);
  await tester.tap(find.byKey(const Key('update-profile-weight')));
  await tester.pumpAndSettle();
}

Future<void> _openTargetsSheet(
  WidgetTester tester, {
  _FakeProfileRepository? repository,
}) async {
  await _pump(tester, repository: repository);
  await tester.scrollUntilVisible(
    find.byKey(const Key('edit-profile-targets')),
    350,
  );
  await tester.tap(find.byKey(const Key('edit-profile-targets')));
  await tester.pumpAndSettle();
}

Future<void> _saveTargets(WidgetTester tester) async {
  final save = find.byKey(const Key('save-profile-targets'));
  await tester.ensureVisible(save);
  await tester.pumpAndSettle();
  await tester.tap(save);
  await tester.pumpAndSettle();
}

ProfileSnapshot _profile({
  String? displayName = 'Alper Yılmaz',
  double heightCm = 180,
  double currentWeightKg = 82.4,
  double targetWeightKg = 78,
  double proteinTargetG = 170,
  double carbohydrateTargetG = 280,
  double fatTargetG = 70,
  bool calorieManual = false,
  bool macroManual = false,
}) {
  return ProfileSnapshot(
    email: 'alper@example.com',
    displayName: displayName,
    gender: 'male',
    birthDate: DateTime(1998, 5, 12),
    heightCm: heightCm,
    currentWeightKg: currentWeightKg,
    targetWeightKg: targetWeightKg,
    mainGoal: 'muscle_gain',
    trainingLevel: 'intermediate',
    weeklyTrainingFrequency: 4,
    dailyActivityLevel: 'moderately_active',
    dailyCalorieTarget: 2400,
    proteinTargetG: proteinTargetG,
    carbohydrateTargetG: carbohydrateTargetG,
    fatTargetG: fatTargetG,
    waterTargetMl: 3000,
    calorieTargetIsManual: calorieManual,
    macroTargetsAreManual: macroManual,
  );
}

final _nullableProfile = ProfileSnapshot(
  email: null,
  displayName: null,
  gender: null,
  birthDate: null,
  heightCm: null,
  currentWeightKg: null,
  targetWeightKg: null,
  mainGoal: null,
  trainingLevel: null,
  weeklyTrainingFrequency: null,
  dailyActivityLevel: null,
  dailyCalorieTarget: null,
  proteinTargetG: null,
  carbohydrateTargetG: null,
  fatTargetG: null,
  waterTargetMl: 2500,
  calorieTargetIsManual: false,
  macroTargetsAreManual: false,
);

class _FakeProfileRepository implements ProfileRepository {
  _FakeProfileRepository({
    ProfileSnapshot? profile,
    this.failLoads = false,
    this.failMutations = false,
    this.delayMutations = false,
  }) : profile = profile ?? _profile();

  ProfileSnapshot profile;
  bool failLoads;
  final bool failMutations;
  final bool delayMutations;
  var loads = 0;
  var basicUpdates = 0;
  var weightAdds = 0;
  BasicProfileUpdate? lastBasicUpdate;
  WeightMeasurementInput? lastWeight;
  ProfileTargetsUpdate? lastTargets;
  Completer<Result<void>>? _mutation;

  @override
  Future<Result<ProfileSnapshot>> getProfileSnapshot() async {
    loads++;
    if (failLoads) {
      return const Failure(DatabaseException('Yüklenemedi.'));
    }
    return Success(profile);
  }

  @override
  Future<Result<void>> updateBasicProfile(BasicProfileUpdate input) async {
    basicUpdates++;
    lastBasicUpdate = input;
    profile = _profile(displayName: input.displayName);
    return _mutationResult();
  }

  @override
  Future<Result<void>> addWeightMeasurement(WeightMeasurementInput input) {
    weightAdds++;
    lastWeight = input;
    return _mutationResult();
  }

  @override
  Future<Result<void>> updateTargets(ProfileTargetsUpdate input) {
    lastTargets = input;
    return _mutationResult();
  }

  Future<Result<void>> _mutationResult() {
    if (failMutations) {
      return Future.value(const Failure(DatabaseException('Kaydedilemedi.')));
    }
    if (!delayMutations) return Future.value(const Success(null));
    _mutation = Completer<Result<void>>();
    return _mutation!.future;
  }

  void completeMutation() => _mutation?.complete(const Success(null));
}
