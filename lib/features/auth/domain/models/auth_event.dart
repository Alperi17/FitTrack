import 'package:fittrack/core/error/app_exception.dart';
import 'package:fittrack/features/auth/domain/models/auth_user.dart';

enum AuthEventType {
  initialSession,
  passwordRecovery,
  signedIn,
  signedOut,
  tokenRefreshed,
  userUpdated,
  unknown,
}

class AuthEvent {
  const AuthEvent({required this.type, this.user, this.error});

  final AuthEventType type;
  final AuthUser? user;
  final AppException? error;

  bool get isPasswordRecovery => type == AuthEventType.passwordRecovery;
}
