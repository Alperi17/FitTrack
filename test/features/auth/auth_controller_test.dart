import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/auth/domain/models/auth_submission.dart';
import 'package:fittrack/features/auth/domain/models/auth_user.dart';
import 'package:fittrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:fittrack/features/auth/presentation/controllers/auth_controller.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('kayit sonrasi e-posta dogrulama durumunu yayinlar', () async {
    final repository = _FakeAuthRepository(
      signUpResult: const Success(AuthSubmission(confirmationRequired: true)),
    );
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    final controller = container.read(authControllerProvider.notifier);
    controller.setMode(AuthMode.signUp);
    await controller.submit(email: 'alper@example.com', password: 'password');

    final state = container.read(authControllerProvider);
    expect(state.isLoading, isFalse);
    expect(state.confirmationSent, isTrue);
    expect(state.error, isNull);
  });

  test('giris hatasini form durumuna tasir', () async {
    const exception = AuthenticationException('Invalid credentials');
    final repository = _FakeAuthRepository(
      signInResult: const Failure(exception),
    );
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repository)],
    );
    addTearDown(container.dispose);

    await container
        .read(authControllerProvider.notifier)
        .submit(email: 'alper@example.com', password: 'wrong-password');

    final state = container.read(authControllerProvider);
    expect(state.isLoading, isFalse);
    expect(state.error, same(exception));
  });
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({
    this.signInResult = const Success(
      AuthSubmission(confirmationRequired: false),
    ),
    this.signUpResult = const Success(
      AuthSubmission(confirmationRequired: false),
    ),
  });

  final Result<AuthSubmission> signInResult;
  final Result<AuthSubmission> signUpResult;

  @override
  Stream<AuthUser?> get authStateChanges => const Stream.empty();

  @override
  Future<Result<AuthSubmission>> signIn({
    required String email,
    required String password,
  }) async => signInResult;

  @override
  Future<Result<AuthSubmission>> signUp({
    required String email,
    required String password,
  }) async => signUpResult;

  @override
  Future<Result<void>> signOut() async => const Success(null);
}
