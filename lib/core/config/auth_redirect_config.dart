import 'package:flutter/foundation.dart';

abstract final class AuthRedirectConfig {
  static const scheme = 'com.alper.fittrack';
  static const callbackHost = 'login-callback';
  static const androidEmailConfirmationUrl = '$scheme://$callbackHost/';

  static String? get emailConfirmationRedirectUrl =>
      resolveEmailConfirmationRedirect(
        isWeb: kIsWeb,
        platform: defaultTargetPlatform,
      );

  static String? resolveEmailConfirmationRedirect({
    required bool isWeb,
    required TargetPlatform platform,
  }) {
    if (isWeb || platform != TargetPlatform.android) return null;
    return androidEmailConfirmationUrl;
  }

  static bool shouldHandleAuthCallback(Uri uri) {
    final fragmentParameters = Uri.splitQueryString(uri.fragment);
    final hasAuthParameter =
        uri.queryParameters.containsKey('code') ||
        uri.queryParameters.containsKey('access_token') ||
        uri.queryParameters.containsKey('error') ||
        uri.queryParameters.containsKey('error_code') ||
        uri.queryParameters.containsKey('error_description') ||
        fragmentParameters.containsKey('code') ||
        fragmentParameters.containsKey('access_token') ||
        fragmentParameters.containsKey('error') ||
        fragmentParameters.containsKey('error_code') ||
        fragmentParameters.containsKey('error_description');

    if (!hasAuthParameter) return false;
    if (kIsWeb) return true;
    return uri.scheme == scheme && uri.host == callbackHost;
  }
}
