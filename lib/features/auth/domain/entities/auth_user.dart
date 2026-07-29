import 'package:equatable/equatable.dart';

/// The signed-in identity returned by the auth repository — a lean
/// projection of Supabase's own `User`, kept in the domain layer so nothing
/// outside the data layer needs to know about Supabase types.
class AuthUser extends Equatable {
  const AuthUser({required this.id, this.email, this.phone});

  final String id;
  final String? email;
  final String? phone;

  @override
  List<Object?> get props => [id, email, phone];
}
