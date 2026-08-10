import 'package:fittrack/core/error/app_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract final class AppErrorMapper {
  static AppException map(Object error, StackTrace stackTrace) {
    if (error case final AppException appException) {
      return appException;
    }

    if (error case final AuthException authException) {
      return AuthenticationException(
        authException.message,
        code: authException.code,
        cause: authException,
        stackTrace: stackTrace,
      );
    }

    if (error case final PostgrestException databaseException) {
      return DatabaseException(
        databaseException.message,
        code: databaseException.code,
        cause: databaseException,
        stackTrace: stackTrace,
      );
    }

    return UnknownAppException(
      'Beklenmeyen bir hata olustu.',
      cause: error,
      stackTrace: stackTrace,
    );
  }
}
