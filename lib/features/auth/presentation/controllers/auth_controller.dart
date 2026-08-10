import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/auth/domain/models/auth_submission.dart';
import 'package:fittrack/features/auth/presentation/providers/auth_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AuthMode { signIn, signUp }

class AuthFormState {
  const AuthFormState({
    this.mode = AuthMode.signIn,
    this.isLoading = false,
    this.error,
    this.confirmationSent = false,
  });

  final AuthMode mode;
  final bool isLoading;
  final AppException? error;
  final bool confirmationSent;

  AuthFormState copyWith({
    AuthMode? mode,
    bool? isLoading,
    AppException? error,
    bool clearError = false,
    bool? confirmationSent,
  }) {
    return AuthFormState(
      mode: mode ?? this.mode,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
      confirmationSent: confirmationSent ?? this.confirmationSent,
    );
  }
}

class AuthController extends Notifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  void setMode(AuthMode mode) => state = AuthFormState(mode: mode);

  Future<void> submit({required String email, required String password}) async {
    if (state.isLoading) return;
    state = state.copyWith(
      isLoading: true,
      clearError: true,
      confirmationSent: false,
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
      ),
      failure: (error) => state.copyWith(isLoading: false, error: error),
    );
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
}

final authControllerProvider = NotifierProvider<AuthController, AuthFormState>(
  AuthController.new,
);
