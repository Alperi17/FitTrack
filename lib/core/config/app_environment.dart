import 'package:fittrack/core/error/app_exception.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AppEnvironment {
  const AppEnvironment({
    required this.supabaseUrl,
    required this.supabasePublishableKey,
  });

  factory AppEnvironment.fromEnvironment() {
    const publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
    const legacyAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

    return AppEnvironment(
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabasePublishableKey: publishableKey.isNotEmpty
          ? publishableKey
          : legacyAnonKey,
    );
  }

  final String supabaseUrl;
  final String supabasePublishableKey;

  bool get isSupabaseConfigured =>
      supabaseUrl.trim().isNotEmpty && supabasePublishableKey.trim().isNotEmpty;

  void ensureSupabaseConfigured() {
    if (!isSupabaseConfigured) {
      throw const ConfigurationException(
        'SUPABASE_URL ve SUPABASE_PUBLISHABLE_KEY tanimlanmamis.',
      );
    }
  }
}

final appEnvironmentProvider = Provider<AppEnvironment>((ref) {
  return AppEnvironment.fromEnvironment();
});
