import 'dart:async';

import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/gamification/domain/models/gamification_models.dart';
import 'package:fittrack/features/gamification/domain/repositories/gamification_repository.dart';
import 'package:fittrack/features/gamification/presentation/providers/gamification_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('provider loading ve data durumlarini yayinlar', () async {
    final completer = Completer<Result<GamificationSummary>>();
    final container = ProviderContainer(
      overrides: [
        gamificationRepositoryProvider.overrideWithValue(
          _Repository(() => completer.future),
        ),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(
      gamificationSummaryProvider,
      (previous, next) {},
      fireImmediately: true,
    );
    addTearDown(subscription.close);

    expect(container.read(gamificationSummaryProvider), isA<AsyncLoading>());
    completer.complete(const Success(_summary));
    await container.read(gamificationSummaryProvider.future);
    expect(container.read(gamificationSummaryProvider).value, _summary);
  });

  test('provider repository Failure degerini error olarak yayinlar', () async {
    final container = ProviderContainer(
      retry: (retryCount, error) => null,
      overrides: [
        gamificationRepositoryProvider.overrideWithValue(
          _Repository(
            () async =>
                const Failure(UnknownAppException('Gamification yüklenemedi.')),
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    await expectLater(
      container.read(gamificationSummaryProvider.future),
      throwsA(isA<UnknownAppException>()),
    );
    expect(container.read(gamificationSummaryProvider).hasError, isTrue);
  });
}

class _Repository implements GamificationRepository {
  const _Repository(this.load);

  final Future<Result<GamificationSummary>> Function() load;

  @override
  Future<Result<GamificationSummary>> loadGamification() => load();
}

const _summary = GamificationSummary(
  totalXp: 600,
  level: 2,
  currentLevelXp: 100,
  nextLevelXp: 500,
  weeklyStreak: 3,
  achievements: [],
);
