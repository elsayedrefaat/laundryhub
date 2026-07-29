import 'package:supabase_flutter/supabase_flutter.dart';

/// Contract for authentication against the backend.
///
/// Returns Supabase auth types directly ([AuthResponse], [User], [AuthState])
/// — this is the data-layer boundary for the (currently UI-stubbed) auth
/// feature. A domain layer can be introduced later without changing callers of
/// the concrete [SupabaseAuthDatasource].
abstract interface class AuthDatasource {
  /// Registers a new account. [fullName] is stored in user metadata so the
  /// `handle_new_user` trigger can populate `profiles.full_name`.
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
    String? phone,
  });

  Future<AuthResponse> login({required String email, required String password});

  /// Signs in anonymously. Requires the Supabase project's "Allow anonymous
  /// sign-ins" setting to be enabled, or this throws an [AuthException].
  Future<AuthResponse> loginAsGuest();

  Future<void> logout();

  /// Sends a password-reset email via Supabase Auth.
  Future<void> forgotPassword(String email);

  /// Refreshes the current session's access token.
  Future<AuthResponse> refreshSession();

  /// The currently signed-in user, or `null` if there is no session.
  User? getCurrentUser();

  /// Stream of auth state changes (sign-in, sign-out, token refresh).
  Stream<AuthState> authStateChanges();
}

/// [AuthDatasource] backed by Supabase Auth (GoTrue).
class SupabaseAuthDatasource implements AuthDatasource {
  SupabaseAuthDatasource(this._client);

  final SupabaseClient _client;

  GoTrueClient get _auth => _client.auth;

  @override
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    String? fullName,
    String? phone,
  }) {
    return _auth.signUp(
      email: email,
      password: password,
      data: {'full_name': ?fullName, 'phone': ?phone},
    );
  }

  @override
  Future<AuthResponse> login({required String email, required String password}) {
    return _auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<AuthResponse> loginAsGuest() => _auth.signInAnonymously();

  @override
  Future<void> logout() => _auth.signOut();

  @override
  Future<void> forgotPassword(String email) => _auth.resetPasswordForEmail(email);

  @override
  Future<AuthResponse> refreshSession() => _auth.refreshSession();

  @override
  User? getCurrentUser() => _auth.currentUser;

  @override
  Stream<AuthState> authStateChanges() => _auth.onAuthStateChange;
}
