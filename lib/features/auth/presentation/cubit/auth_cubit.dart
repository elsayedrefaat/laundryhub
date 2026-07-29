import 'dart:async';

import 'package:fpdart/fpdart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/entities/sign_up_result.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/forgot_password.dart';
import '../../domain/usecases/login.dart';
import '../../domain/usecases/login_as_guest.dart';
import '../../domain/usecases/logout.dart';
import '../../domain/usecases/sign_up.dart';
import 'auth_state.dart';

/// App-scoped (single-instance) auth session manager — provided once above
/// the whole app (see `main.dart`), not per-route like the other cubits in
/// this app, since auth status is shared by every screen rather than owned
/// by one.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(
    this._signUp,
    this._login,
    this._loginAsGuest,
    this._logout,
    this._forgotPassword,
    this._repository,
  ) : super(_initialStateFor(_repository)) {
    // Keeps state in sync with session changes this cubit didn't cause
    // itself, e.g. a token refresh failure or a sign-out in another tab.
    _authStateSubscription = _repository.authStateChanges().listen((user) {
      emit(user == null ? const AuthUnauthenticated() : AuthAuthenticated(user));
    });
  }

  final SignUp _signUp;
  final Login _login;
  final LoginAsGuest _loginAsGuest;
  final Logout _logout;
  final ForgotPassword _forgotPassword;
  final AuthRepository _repository;
  late final StreamSubscription<AuthUser?> _authStateSubscription;

  /// Restoring an existing session is Supabase's own job — done inside
  /// `Supabase.initialize` (see `main.dart`) before this cubit is ever
  /// constructed — so the current user, if any, is already available
  /// synchronously the moment the app starts.
  static AuthState _initialStateFor(AuthRepository repository) {
    final user = repository.getCurrentUser();
    return user == null ? const AuthUnauthenticated() : AuthAuthenticated(user);
  }

  /// A [SignUpConfirmationRequired] result does NOT authenticate the
  /// cubit — the account exists but has no session yet (the Supabase
  /// project requires email confirmation first), so [AuthAuthenticated]
  /// is only emitted for [SignUpAuthenticated].
  Future<Either<Failure, SignUpResult>> signUp({
    required String email,
    required String password,
    String? fullName,
    String? phone,
  }) async {
    final result = await _signUp(
      SignUpParams(email: email, password: password, fullName: fullName, phone: phone),
    );
    result.match((_) {}, (signUpResult) {
      if (signUpResult is SignUpAuthenticated) emit(AuthAuthenticated(signUpResult.user));
    });
    return result;
  }

  Future<Either<Failure, AuthUser>> login({required String email, required String password}) async {
    final result = await _login(LoginParams(email: email, password: password));
    result.match((_) {}, (user) => emit(AuthAuthenticated(user)));
    return result;
  }

  /// Signs in as an anonymous guest — see [AuthRepository.loginAsGuest].
  Future<Either<Failure, AuthUser>> loginAsGuest() async {
    final result = await _loginAsGuest(const NoParams());
    result.match((_) {}, (user) => emit(AuthAuthenticated(user)));
    return result;
  }

  Future<Either<Failure, Unit>> logout() async {
    final result = await _logout(const NoParams());
    result.match((_) {}, (_) => emit(const AuthUnauthenticated()));
    return result;
  }

  Future<Either<Failure, Unit>> forgotPassword(String email) => _forgotPassword(email);

  @override
  Future<void> close() {
    _authStateSubscription.cancel();
    return super.close();
  }
}
