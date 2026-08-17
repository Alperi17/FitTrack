import 'dart:async';

import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/auth/domain/models/auth_submission.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthMode { signIn, signUp, forgotPassword }

class AuthFormState {
  const AuthFormState({
    this.mode = AuthMode.signIn,
    this.isLoading = false,
    this.error,
    this.confirmationSent = false,
    this.verificationResent = false,
    this.passwordResetSent = false,
    this.passwordUpdated = false,
    this.resendCooldownSeconds = 0,
    this.pendingEmail,
  });

  final AuthMode mode;
  final bool isLoading;
  final AppException? error;
  final bool confirmationSent;
  final bool verificationResent;
  final bool passwordResetSent;
  final bool passwordUpdated;
  final int resendCooldownSeconds;
  final String? pendingEmail;

  AuthFormState copyWith({
    AuthMode? mode,
    bool? isLoading,
    AppException? error,
    bool clearError = false,
    bool? confirmationSent,
    bool? verificationResent,
    bool? passwordResetSent,
    bool? passwordUpdated,
    int? resendCooldownSeconds,
    String? pendingEmail,
    bool clearPendingEmail = false,
  }) {
    return AuthFormState(
      mode: mode ?? this.mode,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      confirmationSent: confirmationSent ?? this.confirmationSent,
      verificationResent: verificationResent ?? this.verificationResent,
      passwordResetSent: passwordResetSent ?? this.passwordResetSent,
      passwordUpdated: passwordUpdated ?? this.passwordUpdated,
      resendCooldownSeconds:
          resendCooldownSeconds ?? this.resendCooldownSeconds,
      pendingEmail: clearPendingEmail
          ? null
          : pendingEmail ?? this.pendingEmail,
    );
  }
}

final authResendCooldownProvider = Provider<int>((ref) => 60);

class AuthController extends Notifier<AuthFormState> {
  Timer? _resendTimer;

  @override
  AuthFormState build() {
    ref.onDispose(() => _resendTimer?.cancel());
    return const AuthFormState();
  }

  void setMode(AuthMode mode) {
    _resendTimer?.cancel();
    state = AuthFormState(mode: mode);
  }

  Future<void> submit({required String email, required String password}) async {
    if (state.isLoading) return;
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      confirmationSent: false,
      verificationResent: false,
    );
    final repository = ref.read(authRepositoryProvider);
    final result = state.mode == AuthMode.signIn
        ? await repository.signIn(email: email, password: password)
        : await repository.signUp(email: email, password: password);
    state = result.when(
      success: (AuthSubmission submission) => state.copyWith(
        isLoading: false,
        clearError: true,
        confirmationSent: submission.confirmationRequired,
        pendingEmail: submission.confirmationRequired ? email : null,
        clearPendingEmail: !submission.confirmationRequired,
      ),
      failure: (error) => state.copyWith(isLoading: false, error: error),
    );
  }

  Future<void> resendVerification({String? email}) async {
    final targetEmail = (email ?? state.pendingEmail)?.trim();
    if (state.isLoading ||
        state.resendCooldownSeconds > 0 ||
        targetEmail == null ||
        targetEmail.isEmpty) {
      return;
    }

    state = state.copyWith(
      isLoading: true,
      clearError: true,
      verificationResent: false,
    );
    final result = await ref
        .read(authRepositoryProvider)
        .resendVerification(email: targetEmail);
    state = switch (result) {
      Success<void>() => state.copyWith(
        isLoading: false,
        clearError: true,
        verificationResent: true,
        pendingEmail: targetEmail,
      ),
      Failure<void>(:final error) => state.copyWith(
        isLoading: false,
        error: error,
      ),
    };
    if (result is Success<void>) _startResendCooldown();
  }

  Future<void> requestPasswordReset({required String email}) async {
    if (state.isLoading) return;
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      passwordResetSent: false,
    );
    final result = await ref
        .read(authRepositoryProvider)
        .requestPasswordReset(email: email);
    state = switch (result) {
      Success<void>() => state.copyWith(
        isLoading: false,
        clearError: true,
        passwordResetSent: true,
        pendingEmail: email,
      ),
      Failure<void>(:final error) => state.copyWith(
        isLoading: false,
        error: error,
      ),
    };
  }

  Future<void> updatePassword({required String password}) async {
    if (state.isLoading) return;
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      passwordUpdated: false,
    );
    final result = await ref
        .read(authRepositoryProvider)
        .updatePassword(password: password);
    state = switch (result) {
      Success<void>() => state.copyWith(
        isLoading: false,
        clearError: true,
        passwordUpdated: true,
      ),
      Failure<void>(:final error) => state.copyWith(
        isLoading: false,
        error: error,
      ),
    };
  }

  Future<void> signOut() async {
    if (state.isLoading) return;
    state = state.copyWith(isLoading: true, clearError: true);
    final result = await ref.read(authRepositoryProvider).signOut();
    state = switch (result) {
      Success<void>() => const AuthFormState(),
      Failure<void>(:final error) => state.copyWith(
        isLoading: false,
        error: error,
      ),
    };
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    state = state.copyWith(
      resendCooldownSeconds: ref.read(authResendCooldownProvider),
    );
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final next = state.resendCooldownSeconds - 1;
      state = state.copyWith(resendCooldownSeconds: next.clamp(0, 60));
      if (next <= 0) timer.cancel();
    });
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthFormState>(
  AuthController.new,
);
