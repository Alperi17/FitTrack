import 'dart:async';

import 'package:fittrack/app/app.dart';
import 'package:fittrack/core/config/app_environment.dart';
import 'package:fittrack/core/config/auth_redirect_config.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> bootstrap() async {
  await runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        Zone.current.handleUncaughtError(
          details.exception,
          details.stack ?? StackTrace.current,
        );
      };

      final environment = AppEnvironment.fromEnvironment();
      SupabaseClient? supabaseClient;

      if (environment.isSupabaseConfigured) {
        await Supabase.initialize(
          url: environment.supabaseUrl,
          publishableKey: environment.supabasePublishableKey,
          authOptions: FlutterAuthClientOptions(
            authFlowType: AuthFlowType.pkce,
            detectSessionInUri: true,
            persistSession: true,
            detectSessionInUriPredicate:
                AuthRedirectConfig.shouldHandleAuthCallback,
          ),
        );
        supabaseClient = Supabase.instance.client;
      }

      runApp(
        ProviderScope(
          overrides: [
            appEnvironmentProvider.overrideWithValue(environment),
            if (supabaseClient != null)
              supabaseClientProvider.overrideWithValue(supabaseClient),
          ],
          child: const FitnessApp(),
        ),
      );
    },
    (error, stackTrace) {
      debugPrint('Uncaught application error: $error');
      debugPrintStack(stackTrace: stackTrace);
    },
  );
}
