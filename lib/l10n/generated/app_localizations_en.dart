// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'FitTrack';

  @override
  String get foundationReady => 'Application foundation is ready';

  @override
  String get unexpectedError => 'An unexpected error occurred.';

  @override
  String get retry => 'Try again';

  @override
  String get authSubtitle =>
      'Continue your training and nutrition plan where you left off.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get passwordTooShort => 'Password must be at least 8 characters.';

  @override
  String get authError =>
      'The request could not be completed. Check your details and try again.';

  @override
  String get confirmationEmailSent =>
      'A confirmation link was sent to your email address.';
}
