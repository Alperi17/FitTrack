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

  @override
  String get checkEmailTitle => 'Check your email';

  @override
  String get checkEmailDescription =>
      'Open the confirmation link to activate your account.';

  @override
  String get resendVerification => 'Resend confirmation email';

  @override
  String get verificationEmailResent =>
      'The confirmation email was sent again.';

  @override
  String resendCooldown(int seconds) {
    return 'You can resend in $seconds seconds';
  }

  @override
  String get forgotPassword => 'Forgot password';

  @override
  String get resetPasswordTitle => 'Reset your password';

  @override
  String get resetPasswordDescription =>
      'Enter the email address where we should send the password reset link.';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get resetEmailSent =>
      'A password reset link was sent to your email address.';

  @override
  String get backToSignIn => 'Back to sign in';

  @override
  String get newPasswordTitle => 'Set a new password';

  @override
  String get newPasswordDescription =>
      'Create a new password with at least 8 characters.';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm new password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get updatePassword => 'Update password';

  @override
  String get passwordUpdated => 'Your password was updated.';

  @override
  String get invalidAuthLink =>
      'This link is invalid or has expired. Please request a new link.';

  @override
  String get dismiss => 'Dismiss';
}
