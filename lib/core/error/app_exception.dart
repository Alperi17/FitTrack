sealed class AppException implements Exception {
  const AppException(this.message, {this.code, this.cause, this.stackTrace});

  final String message;
  final String? code;
  final Object? cause;
  final StackTrace? stackTrace;

  @override
  String toString() => '$runtimeType(code: $code, message: $message)';
}

final class ConfigurationException extends AppException {
  const ConfigurationException(
    super.message, {
    super.code = 'configuration_error',
    super.cause,
    super.stackTrace,
  });
}

final class AuthenticationException extends AppException {
  const AuthenticationException(
    super.message, {
    super.code,
    super.cause,
    super.stackTrace,
  });
}

final class DatabaseException extends AppException {
  const DatabaseException(
    super.message, {
    super.code,
    super.cause,
    super.stackTrace,
  });
}

final class UnknownAppException extends AppException {
  const UnknownAppException(
    super.message, {
    super.code = 'unknown_error',
    super.cause,
    super.stackTrace,
  });
}
