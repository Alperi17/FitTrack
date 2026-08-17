import 'package:fittrack/core/config/auth_redirect_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthRedirectConfig', () {
    test('Android kayitlarini mobil callback adresine yonlendirir', () {
      final redirect = AuthRedirectConfig.resolveEmailConfirmationRedirect(
        isWeb: false,
        platform: TargetPlatform.android,
      );

      expect(redirect, 'com.alper.fittrack://login-callback/');
    });

    test('web ve diger platformlarda Site URL davranisini korur', () {
      expect(
        AuthRedirectConfig.resolveEmailConfirmationRedirect(
          isWeb: true,
          platform: TargetPlatform.android,
        ),
        isNull,
      );
      expect(
        AuthRedirectConfig.resolveEmailConfirmationRedirect(
          isWeb: false,
          platform: TargetPlatform.iOS,
        ),
        isNull,
      );
    });

    test('yalniz FitTrack auth callback baglantilarini kabul eder', () {
      expect(
        AuthRedirectConfig.shouldHandleAuthCallback(
          Uri.parse('com.alper.fittrack://login-callback/?code=pkce-code'),
        ),
        isTrue,
      );
      expect(
        AuthRedirectConfig.shouldHandleAuthCallback(
          Uri.parse('other.app://login-callback/?code=pkce-code'),
        ),
        isFalse,
      );
      expect(
        AuthRedirectConfig.shouldHandleAuthCallback(
          Uri.parse('com.alper.fittrack://login-callback/'),
        ),
        isFalse,
      );
    });

    test('expired callback hatalarini SDK isleyicisine aktarir', () {
      final uri = Uri.parse(
        'com.alper.fittrack://login-callback/'
        '?error=access_denied&error_code=otp_expired'
        '&error_description=Email+link+is+invalid+or+has+expired',
      );

      expect(AuthRedirectConfig.shouldHandleAuthCallback(uri), isTrue);
    });

    test('desteklenmeyen callback parametrelerini yok sayar', () {
      final uri = Uri.parse(
        'com.alper.fittrack://login-callback/?source=notification',
      );

      expect(AuthRedirectConfig.shouldHandleAuthCallback(uri), isFalse);
    });
  });
}
