import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/auth/domain/models/auth_event.dart';
import 'package:fittrack/features/auth/domain/models/auth_submission.dart';
import 'package:fittrack/features/auth/domain/models/auth_user.dart';

abstract interface class AuthRepository {
  Stream<AuthUser?> get authStateChanges;
  Stream<AuthEvent> get authEvents;

  Future<Result<AuthSubmission>> signIn({
    required String email,
    required String password,
  });
  Future<Result<AuthSubmission>> signUp({
    required String email,
    required String password,
  });
  Future<Result<void>> resendVerification({required String email});
  Future<Result<void>> requestPasswordReset({required String email});
  Future<Result<void>> updatePassword({required String password});
  Future<Result<void>> signOut();
}
