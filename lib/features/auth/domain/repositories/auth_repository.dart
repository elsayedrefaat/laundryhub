import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entities/auth_user.dart';
import '../entities/sign_up_result.dart';

/// Source of truth for the signed-in user's authentication session.
abstract class AuthRepository {
  /// Registers a new account. Whether this also signs the account in
  /// depends on the Supabase project's "Confirm email" setting — see
  /// [SignUpResult].
  Future<Either<Failure, SignUpResult>> signUp({
    required String email,
    required String password,
    String? fullName,
    String? phone,
  });

  Future<Either<Failure, AuthUser>> login({required String email, required String password});

  /// Signs in as an anonymous guest — no credentials, no persistent
  /// identity. Backs the Login/Sign Up screens' Google/Apple buttons, which
  /// have no real OAuth provider configured yet. Requires the Supabase
  /// project's "Allow anonymous sign-ins" setting to be enabled.
  Future<Either<Failure, AuthUser>> loginAsGuest();

  Future<Either<Failure, Unit>> logout();

  /// Sends a password-reset email.
  Future<Either<Failure, Unit>> forgotPassword(String email);

  /// The currently signed-in user, or `null` if there is no session —
  /// answered synchronously from the locally persisted/restored session, so
  /// callers can check auth status without an `await`.
  AuthUser? getCurrentUser();

  /// Emits the signed-in user on every auth change (sign-in, sign-out, token
  /// refresh), or `null` when there is no session.
  Stream<AuthUser?> authStateChanges();
}
