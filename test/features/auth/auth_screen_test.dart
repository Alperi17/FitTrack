import 'package:fittrack/app/theme/app_theme.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/auth/domain/models/auth_event.dart';
import 'package:fittrack/features/auth/domain/models/auth_submission.dart';
import 'package:fittrack/features/auth/domain/models/auth_user.dart';
import 'package:fittrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:fittrack/features/auth/presentation/screens/auth_screen.dart';
import 'package:fittrack/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('giris formu ve sifremi unuttum aksiyonu gorunur', (
    tester,
  ) async {
    await _pumpAuthScreen(tester, repository: _FakeAuthRepository());

    expect(find.text('FitTrack'), findsOneWidget);
    expect(find.text('Şifremi unuttum'), findsOneWidget);
    expect(find.byKey(const Key('auth-email-field')), findsOneWidget);
    expect(find.byKey(const Key('auth-password-field')), findsOneWidget);
  });

  testWidgets('sifre sifirlama istegi basari durumunu gosterir', (
    tester,
  ) async {
    final repository = _FakeAuthRepository();
    await _pumpAuthScreen(tester, repository: repository);

    await tester.tap(find.text('Şifremi unuttum'));
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('auth-email-field')),
      'alper@example.com',
    );
    await tester.tap(
      find.widgetWithText(FilledButton, 'Sıfırlama bağlantısı gönder'),
    );
    await tester.pump();

    expect(repository.resetEmail, 'alper@example.com');
    expect(
      find.text('Şifre yenileme bağlantısı e-posta adresine gönderildi.'),
      findsOneWidget,
    );
  });

  testWidgets('recovery eventi yeni sifre formunu acar', (tester) async {
    final repository = _FakeAuthRepository();
    await _pumpAuthScreen(
      tester,
      repository: repository,
      authEvent: const AuthEvent(
        type: AuthEventType.passwordRecovery,
        user: AuthUser(id: 'user-id', email: 'alper@example.com'),
      ),
    );

    expect(find.text('Yeni şifre belirle'), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('auth-password-field')),
      'new-password',
    );
    await tester.enterText(
      find.byKey(const Key('password-confirmation-field')),
      'new-password',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Şifreyi güncelle'));
    await tester.pump();

    expect(repository.updatedPassword, 'new-password');
  });

  testWidgets('kayit sonrasi confirmation ve resend durumunu gosterir', (
    tester,
  ) async {
    final repository = _FakeAuthRepository(
      signUpResult: const Success(AuthSubmission(confirmationRequired: true)),
    );
    await _pumpAuthScreen(tester, repository: repository);

    await tester.tap(find.text('Kayıt ol').first);
    await tester.pump();
    await tester.enterText(
      find.byKey(const Key('auth-email-field')),
      'alper@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('auth-password-field')),
      'password',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Kayıt ol'));
    await tester.pump();

    expect(find.text('E-postanı kontrol et'), findsOneWidget);
    final resendButton = find.text('Doğrulama e-postasını yeniden gönder');
    await tester.ensureVisible(resendButton);
    await tester.tap(resendButton);
    await tester.pump();

    expect(repository.resentEmail, 'alper@example.com');
    expect(
      find.text('Doğrulama e-postası yeniden gönderildi.'),
      findsOneWidget,
    );
  });

  testWidgets('gecersiz callback kullaniciya acik hata gosterir', (
    tester,
  ) async {
    await _pumpAuthScreen(
      tester,
      repository: _FakeAuthRepository(),
      authEvent: const AuthEvent(
        type: AuthEventType.unknown,
        error: AuthenticationException('otp_expired'),
      ),
    );

    expect(
      find.text(
        'Bu bağlantı geçersiz veya süresi dolmuş. '
        'Lütfen yeni bir bağlantı iste.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('form validation ve auth error durumlarini gosterir', (
    tester,
  ) async {
    final repository = _FakeAuthRepository(
      signInResult: const Failure(AuthenticationException('invalid login')),
    );
    await _pumpAuthScreen(tester, repository: repository);

    await tester.enterText(
      find.byKey(const Key('auth-email-field')),
      'alper@example.com',
    );
    await tester.enterText(
      find.byKey(const Key('auth-password-field')),
      'wrong-password',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Giriş yap'));
    await tester.pump();

    expect(
      find.text('İşlem tamamlanamadı. Bilgilerini kontrol edip tekrar dene.'),
      findsOneWidget,
    );
  });
}

Future<void> _pumpAuthScreen(
  WidgetTester tester, {
  required _FakeAuthRepository repository,
  AuthEvent authEvent = const AuthEvent(type: AuthEventType.initialSession),
}) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        authEventProvider.overrideWithValue(AsyncData(authEvent)),
      ],
      child: MaterialApp(
        theme: AppTheme.light,
        locale: const Locale('tr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const AuthScreen(),
      ),
    ),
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
  });

  final Result<AuthSubmission> signInResult;
  final Result<AuthSubmission> signUpResult;
  String? resetEmail;
  String? resentEmail;
  String? updatedPassword;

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
    return const Success(null);
  }

  @override
  Future<Result<void>> requestPasswordReset({required String email}) async {
    resetEmail = email;
    return const Success(null);
  }

  @override
  Future<Result<void>> updatePassword({required String password}) async {
    updatedPassword = password;
    return const Success(null);
  }

  @override
  Future<Result<void>> signOut() async => const Success(null);
}
