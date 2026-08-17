import 'package:fittrack/core/config/auth_redirect_config.dart';
import 'package:fittrack/core/supabase/supabase_providers.dart';
import 'package:fittrack/features/auth/data/repositories/supabase_auth_repository.dart';
import 'package:fittrack/features/auth/data/services/auth_service.dart';
import 'package:fittrack/features/auth/domain/models/auth_event.dart';
import 'package:fittrack/features/auth/domain/models/auth_user.dart';
import 'package:fittrack/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService(
    ref.watch(supabaseClientProvider),
    emailRedirectTo: AuthRedirectConfig.emailConfirmationRedirectUrl,
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return SupabaseAuthRepository(ref.watch(authServiceProvider));
});

final authStateProvider = StreamProvider<AuthUser?>((ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
});

final authEventProvider = StreamProvider<AuthEvent>((ref) {
  return ref.watch(authRepositoryProvider).authEvents;
});
