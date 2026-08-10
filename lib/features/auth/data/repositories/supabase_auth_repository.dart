import 'package:fittrack/core/data/repository_base.dart';
import 'package:fittrack/core/data/result.dart';
import 'package:fittrack/features/auth/data/services/auth_service.dart';
import 'package:fittrack/features/auth/domain/models/auth_submission.dart';
import 'package:fittrack/features/auth/domain/models/auth_user.dart';
import 'package:fittrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show User;

class SupabaseAuthRepository extends RepositoryBase implements AuthRepository {
  const SupabaseAuthRepository(this._service);

  final AuthService _service;

  @override
  Stream<AuthUser?> get authStateChanges =>
      _service.authStateChanges.map(_mapUser);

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
  Future<Result<void>> signOut() => guard(_service.signOut);

  static AuthUser? _mapUser(User? user) {
    if (user == null) return null;
    return AuthUser(id: user.id, email: user.email);
  }
}
