import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/auth/domain/models/auth_submission.dart';
import 'package:fittrack/features/auth/domain/models/auth_user.dart';

abstract interface class AuthRepository {
  Stream<AuthUser?> get authStateChanges;

  Future<Result<AuthSubmission>> signIn({
    required String email,
    required String password,
  });
  Future<Result<AuthSubmission>> signUp({
    required String email,
    required String password,
  });
  Future<Result<void>> signOut();
}
