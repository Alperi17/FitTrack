import 'dart:async';

import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/core/error/app_error_mapper.dart';
import 'package:fittrack/features/auth/data/services/auth_service.dart';
import 'package:fittrack/features/auth/domain/models/auth_event.dart';
import 'package:fittrack/features/auth/domain/models/auth_submission.dart';
import 'package:fittrack/features/auth/domain/models/auth_user.dart';
import 'package:fittrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    show AuthChangeEvent, AuthState, User;

class SupabaseAuthRepository extends RepositoryBase implements AuthRepository {
  const SupabaseAuthRepository(this._service);

  final AuthService _service;

  @override
  Stream<AuthUser?> get authStateChanges => _service.authStateChanges.transform(
    StreamTransformer.fromHandlers(
      handleData: (user, sink) => sink.add(_mapUser(user)),
      handleError: (error, stackTrace, sink) {
        // A rejected auth callback must not replace the whole app with the
        // startup error screen. The callback stream below surfaces that error.
        sink.add(_mapUser(_service.currentUser));
      },
    ),
  );

  @override
  Stream<AuthEvent> get authEvents => _service.authEvents.transform(
    StreamTransformer<AuthState, AuthEvent>.fromHandlers(
      handleData: (state, sink) {
        sink.add(
          AuthEvent(
            type: _mapEventType(state.event),
            user: _mapUser(state.session?.user),
          ),
        );
      },
      handleError: (error, stackTrace, sink) {
        sink.add(
          AuthEvent(
            type: AuthEventType.unknown,
            user: _mapUser(_service.currentUser),
            error: AppErrorMapper.map(error, stackTrace),
          ),
        );
      },
    ),
  );

  @override
  Future<Result<AuthSubmission>> signIn({
    required String email,
    required String password,
  }) {
    return guard(() async {
      final response = await _service.signIn(email: email, password: password);
      return AuthSubmission(confirmationRequired: response.session == null);
    });
  }

  @override
  Future<Result<AuthSubmission>> signUp({
    required String email,
    required String password,
  }) {
    return guard(() async {
      final response = await _service.signUp(email: email, password: password);
      return AuthSubmission(confirmationRequired: response.session == null);
    });
  }

  @override
  Future<Result<void>> resendVerification({required String email}) {
    return guard(() async {
      await _service.resendVerification(email: email);
    });
  }

  @override
  Future<Result<void>> requestPasswordReset({required String email}) {
    return guard(() => _service.requestPasswordReset(email: email));
  }

  @override
  Future<Result<void>> updatePassword({required String password}) {
    return guard(() async {
      await _service.updatePassword(password: password);
    });
  }

  @override
  Future<Result<void>> signOut() => guard(_service.signOut);

  static AuthUser? _mapUser(User? user) {
    if (user == null) return null;
    return AuthUser(id: user.id, email: user.email);
  }

  static AuthEventType _mapEventType(AuthChangeEvent event) {
    return switch (event) {
      AuthChangeEvent.initialSession => AuthEventType.initialSession,
      AuthChangeEvent.passwordRecovery => AuthEventType.passwordRecovery,
      AuthChangeEvent.signedIn => AuthEventType.signedIn,
      AuthChangeEvent.signedOut => AuthEventType.signedOut,
      AuthChangeEvent.tokenRefreshed => AuthEventType.tokenRefreshed,
      AuthChangeEvent.userUpdated => AuthEventType.userUpdated,
      _ => AuthEventType.unknown,
    };
  }
}
