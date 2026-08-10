import 'package:fittrack/core/config/app_environment.dart';
import 'package:fittrack/core/error/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppEnvironment', () {
    test('iki Supabase degeri de varsa yapilandirilmis kabul edilir', () {
      const environment = AppEnvironment(
        supabaseUrl: 'https://example.supabase.co',
        supabasePublishableKey: 'publishable-key',
      );

      expect(environment.isSupabaseConfigured, isTrue);
      expect(environment.ensureSupabaseConfigured, returnsNormally);
    });

    test('eksik Supabase degerinde acik bir config hatasi verir', () {
      const environment = AppEnvironment(
        supabaseUrl: '',
        supabasePublishableKey: '',
      );

      expect(environment.isSupabaseConfigured, isFalse);
      expect(
        environment.ensureSupabaseConfigured,
        throwsA(isA<ConfigurationException>()),
      );
    });
  });
}
