import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/auth/domain/models/auth_event.dart';
import 'package:fittrack/features/auth/domain/models/auth_submission.dart';
import 'package:fittrack/features/auth/domain/models/auth_user.dart';
import 'package:fittrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:fittrack/features/auth/presentation/controllers/auth_controller.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('kayıt sonrası e-posta doğrulama durumunu yayınlar', () async {
    final repository = _FakeAuthRepository(
      signUpResult: const Success(AuthSubmission(confirmationRequired: true)),
    );
    final container = _container(repository);
    addTearDown(container.dispose);

    final controller = container.read(authControllerProvider.notifier);
    controller.setMode(AuthMode.signUp);
    await controller.submit(email: 'alper@example.com', password: 'password');

    final state = container.read(authControllerProvider);
    expect(state.isLoading, isFalse);
    expect(state.confirmationSent, isTrue);
    expect(state.pendingEmail, 'alper@example.com');
    expect(state.error, isNull);
  });

  test('kayıt hatasını form durumuna taşır', () async {
    const exception = AuthenticationException('User already registered');
    final repository = _FakeAuthRepository(
      signUpResult: const Failure(exception),
    );
    final container = _container(repository);
    addTearDown(container.dispose);

    final controller = container.read(authControllerProvider.notifier);
    controller.setMode(AuthMode.signUp);
    await controller.submit(email: 'alper@example.com', password: 'password');

    expect(container.read(authControllerProvider).error, same(exception));
  });

  test('giriş hatasını form durumuna taşır', () async {
    const exception = AuthenticationException('Invalid credentials');
    final repository = _FakeAuthRepository(
      signInResult: const Failure(exception),
    );
    final container = _container(repository);
    addTearDown(container.dispose);

    await container
        .read(authControllerProvider.notifier)
        .submit(email: 'alper@example.com', password: 'wrong-password');

    final state = container.read(authControllerProvider);
    expect(state.isLoading, isFalse);
    expect(state.error, same(exception));
  });

  test('doğrulama e-postasını yeniden gönderir ve cooldown başlatır', () async {
    final repository = _FakeAuthRepository();
    final container = _container(repository);
    addTearDown(container.dispose);

    await container
        .read(authControllerProvider.notifier)
        .resendVerification(email: 'alper@example.com');

    final state = container.read(authControllerProvider);
    expect(repository.resentEmail, 'alper@example.com');
    expect(state.verificationResent, isTrue);
    expect(state.resendCooldownSeconds, 60);
  });

  test('doğrulama e-postası yeniden gönderme hatasını yayınlar', () async {
    const exception = AuthenticationException('rate limit');
    final repository = _FakeAuthRepository(
      resendResult: const Failure(exception),
    );
    final container = _container(repository);
    addTearDown(container.dispose);

    await container
        .read(authControllerProvider.notifier)
        .resendVerification(email: 'alper@example.com');

    expect(container.read(authControllerProvider).error, same(exception));
  });

  test('şifre sıfırlama e-postası başarı durumunu yayınlar', () async {
    final repository = _FakeAuthRepository();
    final container = _container(repository);
    addTearDown(container.dispose);

    await container
        .read(authControllerProvider.notifier)
        .requestPasswordReset(email: 'alper@example.com');

    final state = container.read(authControllerProvider);
    expect(repository.resetEmail, 'alper@example.com');
    expect(state.passwordResetSent, isTrue);
    expect(state.error, isNull);
  });

  test('şifre sıfırlama e-postası hatasını yayınlar', () async {
    const exception = AuthenticationException('email rate limit');
    final repository = _FakeAuthRepository(
      resetResult: const Failure(exception),
    );
    final container = _container(repository);
    addTearDown(container.dispose);

    await container
        .read(authControllerProvider.notifier)
        .requestPasswordReset(email: 'alper@example.com');

    expect(container.read(authControllerProvider).error, same(exception));
  });

  test('yeni şifreyi günceller', () async {
    final repository = _FakeAuthRepository();
    final container = _container(repository);
    addTearDown(container.dispose);

    await container
        .read(authControllerProvider.notifier)
        .updatePassword(password: 'new-password');

    final state = container.read(authControllerProvider);
    expect(repository.updatedPassword, 'new-password');
    expect(state.passwordUpdated, isTrue);
    expect(state.error, isNull);
  });

  test('şifre güncelleme hatasını yayınlar', () async {
    const exception = AuthenticationException('session expired');
    final repository = _FakeAuthRepository(
      updateResult: const Failure(exception),
    );
    final container = _container(repository);
    addTearDown(container.dispose);

    await container
        .read(authControllerProvider.notifier)
        .updatePassword(password: 'new-password');

    expect(container.read(authControllerProvider).error, same(exception));
  });

  test('logout başarıyla form durumunu sıfırlar', () async {
    final repository = _FakeAuthRepository();
    final container = _container(repository);
    addTearDown(container.dispose);

    container
        .read(authControllerProvider.notifier)
        .setMode(AuthMode.forgotPassword);
    await container.read(authControllerProvider.notifier).signOut();

    expect(repository.signOutCalled, isTrue);
    expect(container.read(authControllerProvider).mode, AuthMode.signIn);
  });

  test('logout hatasını form durumuna taşır', () async {
    const exception = AuthenticationException('network error');
    final repository = _FakeAuthRepository(
      signOutResult: const Failure(exception),
    );
    final container = _container(repository);
    addTearDown(container.dispose);

    await container.read(authControllerProvider.notifier).signOut();

    expect(container.read(authControllerProvider).error, same(exception));
  });
}

ProviderContainer _container(_FakeAuthRepository repository) {
  return ProviderContainer(
    overrides: [authRepositoryProvider.overrideWithValue(repository)],
  );
}

class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({
    this.signInResult = const Success(
      AuthSubmission(confirmationRequired: false),
    ),
    this.signUpResult = const Success(
      AuthSubmission(confirmationRequired: false),
    ),
    this.resendResult = const Success(null),
    this.resetResult = const Success(null),
    this.updateResult = const Success(null),
    this.signOutResult = const Success(null),
  });

  final Result<AuthSubmission> signInResult;
  final Result<AuthSubmission> signUpResult;
  final Result<void> resendResult;
  final Result<void> resetResult;
  final Result<void> updateResult;
  final Result<void> signOutResult;

  String? resentEmail;
  String? resetEmail;
  String? updatedPassword;
  bool signOutCalled = false;

  @override
  Stream<AuthEvent> get authEvents => const Stream.empty();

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
  Future<Result<void>> resendVerification({required String email}) async {
    resentEmail = email;
    return resendResult;
  }

  @override
  Future<Result<void>> requestPasswordReset({required String email}) async {
    resetEmail = email;
    return resetResult;
  }

  @override
  Future<Result<void>> updatePassword({required String password}) async {
    updatedPassword = password;
    return updateResult;
  }

  @override
  Future<Result<void>> signOut() async {
    signOutCalled = true;
    return signOutResult;
  }
}
