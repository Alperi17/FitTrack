import 'package:fittrack/core/supabase/supabase_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService extends SupabaseService {
  const AuthService(super.client, {this.emailRedirectTo});

  final String? emailRedirectTo;

  User? get currentUser => client.auth.currentUser;

  Stream<AuthState> get authEvents => client.auth.onAuthStateChange;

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

  Future<ResendResponse> resendVerification({required String email}) {
    return client.auth.resend(
      type: OtpType.signup,
      email: email,
      emailRedirectTo: emailRedirectTo,
    );
  }

  Future<void> requestPasswordReset({required String email}) {
    return client.auth.resetPasswordForEmail(
      email,
      redirectTo: emailRedirectTo,
    );
  }

  Future<UserResponse> updatePassword({required String password}) {
    return client.auth.updateUser(UserAttributes(password: password));
  }

  Future<void> signOut() => client.auth.signOut();
}
