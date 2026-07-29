import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthResponse, AuthUser;
import 'package:supabase_flutter/supabase_flutter.dart' as supabase show AuthResponse;

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/sign_up_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_datasource.dart';

/// [AuthRepository] backed by Supabase Auth (via [AuthDatasource]).
///
/// Translates Supabase's `User`/`AuthResponse`/`AuthState` into the domain
/// [AuthUser] so nothing outside this data layer depends on Supabase types,
/// and converts thrown [AuthException]/[PostgrestException]s into [Failure]s.
class SupabaseAuthRepository with SupabaseFailureMapper implements AuthRepository {
  SupabaseAuthRepository(this._datasource);

  final AuthDatasource _datasource;

  @override
  Future<Either<Failure, SignUpResult>> signUp({
    required String email,
    required String password,
    String? fullName,
    String? phone,
  }) {
    return guard(() async {
      final response = await _datasource.signUp(
        email: email,
        password: password,
        fullName: fullName,
        phone: phone,
      );
      final user = response.user;
      if (user == null) {
        return const Left(UnexpectedFailure('Something went wrong. Please try again.'));
      }
      // A null session (with the "Confirm email" project setting on) means
      // the account was created but isn't signed in yet — the caller must
      // not treat this the same as a normal, immediately-authenticated
      // sign-up.
      final authUser = _toAuthUser(user);
      return Right(
        response.session == null
            ? SignUpConfirmationRequired(authUser)
            : SignUpAuthenticated(authUser),
      );
    });
  }

  @override
  Future<Either<Failure, AuthUser>> login({required String email, required String password}) {
    return guard(() async {
      final response = await _datasource.login(email: email, password: password);
      return _userOrFailure(response);
    });
  }

  @override
  Future<Either<Failure, AuthUser>> loginAsGuest() {
    return guard(() async {
      final response = await _datasource.loginAsGuest();
      return _userOrFailure(response);
    });
  }

  @override
  Future<Either<Failure, Unit>> logout() {
    return guard(() async {
      await _datasource.logout();
      return const Right(unit);
    });
  }

  @override
  Future<Either<Failure, Unit>> forgotPassword(String email) {
    return guard(() async {
      await _datasource.forgotPassword(email);
      return const Right(unit);
    });
  }

  @override
  AuthUser? getCurrentUser() {
    final user = _datasource.getCurrentUser();
    return user == null ? null : _toAuthUser(user);
  }

  @override
  Stream<AuthUser?> authStateChanges() {
    return _datasource.authStateChanges().map((state) {
      final user = state.session?.user;
      return user == null ? null : _toAuthUser(user);
    });
  }

  Either<Failure, AuthUser> _userOrFailure(supabase.AuthResponse response) {
    final user = response.user;
    if (user == null) {
      return const Left(UnexpectedFailure('Something went wrong. Please try again.'));
    }
    return Right(_toAuthUser(user));
  }

  AuthUser _toAuthUser(User user) => AuthUser(id: user.id, email: user.email, phone: user.phone);
}
