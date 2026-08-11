import 'package:fittrack/app/router/app_flow_provider.dart';
import 'package:fittrack/core/config/app_environment.dart';
import 'package:fittrack/features/auth/domain/models/auth_user.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:fittrack/features/onboarding/presentation/providers/onboarding_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _environment = AppEnvironment(
  supabaseUrl: 'https://example.supabase.co',
  supabasePublishableKey: 'publishable-key',
);

void main() {
  test('oturumsuz kullaniciyi authentication akimina yonlendirir', () async {
    final container = ProviderContainer(
      overrides: [
        appEnvironmentProvider.overrideWithValue(_environment),
        authStateProvider.overrideWithValue(const AsyncData<AuthUser?>(null)),
      ],
    );
    addTearDown(container.dispose);

    expect(
      container.read(appFlowProvider).destination,
      AppDestination.authentication,
    );
  });

  test('onboarding tamamlanmadiysa onboarding akimina yonlendirir', () async {
    final container = _authenticatedContainer(onboardingCompleted: false);
    addTearDown(container.dispose);

    expect(
      container.read(appFlowProvider).destination,
      AppDestination.onboarding,
    );
  });

  test('onboarding tamamlandiysa ana uygulamaya yonlendirir', () async {
    final container = _authenticatedContainer(onboardingCompleted: true);
    addTearDown(container.dispose);

    expect(container.read(appFlowProvider).destination, AppDestination.home);
  });
}

ProviderContainer _authenticatedContainer({required bool onboardingCompleted}) {
  return ProviderContainer(
    overrides: [
      appEnvironmentProvider.overrideWithValue(_environment),
      authStateProvider.overrideWithValue(
        const AsyncData(AuthUser(id: 'user-id', email: 'alper@example.com')),
      ),
      onboardingCompletedProvider.overrideWithValue(
        AsyncData(onboardingCompleted),
      ),
    ],
  );
}
