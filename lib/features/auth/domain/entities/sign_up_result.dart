import 'package:equatable/equatable.dart';

import 'auth_user.dart';

/// The outcome of [AuthRepository.signUp] — Supabase's own `AuthResponse`
/// stays inside the data layer, but callers still need to tell these two
/// cases apart (a plain [AuthUser] can't), since only one of them means the
/// new account is actually signed in:
///
///  * [SignUpAuthenticated] — "Confirm email" is off in the Supabase
///    project, so `signUp` returned a live session. The account is signed
///    in immediately.
///  * [SignUpConfirmationRequired] — "Confirm email" is on, so `signUp`
///    created the account but returned no session. The account is NOT
///    signed in until the user verifies their email.
sealed class SignUpResult extends Equatable {
  const SignUpResult(this.user);

  final AuthUser user;

  @override
  List<Object?> get props => [user];
}

class SignUpAuthenticated extends SignUpResult {
  const SignUpAuthenticated(super.user);
}

class SignUpConfirmationRequired extends SignUpResult {
  const SignUpConfirmationRequired(super.user);
}
