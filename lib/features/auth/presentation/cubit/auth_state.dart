import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_user.dart';

/// The app-wide authentication status — whether there is a signed-in user
/// right now. Sign-up/login/logout failures are surfaced directly to the
/// calling screen (see `AuthCubit`'s method return values) rather than
/// through this state, since [AuthCubit] is a single, app-scoped instance
/// shared by unrelated screens — a transient error from one screen's form
/// submission has no business being observed by another.
sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);

  final AuthUser user;

  @override
  List<Object?> get props => [user];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}
