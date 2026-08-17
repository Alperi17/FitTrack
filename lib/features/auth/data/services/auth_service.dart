import 'package:fittrack/core/supabase/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService extends SupabaseService {
  const AuthService(super.client, {this.emailRedirectTo});

  final String? emailRedirectTo;

  Stream<User?> get authStateChanges async* {
    yield client.auth.currentUser;
    yield* client.auth.onAuthStateChange.map((event) => event.session?.user);
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUp({
    required String email,
    required String password,
  }) {
    return client.auth.signUp(
      email: email,
      password: password,
      emailRedirectTo: emailRedirectTo,
    );
  }

  Future<void> signOut() => client.auth.signOut();
}
