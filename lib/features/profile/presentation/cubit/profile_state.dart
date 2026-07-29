import 'package:equatable/equatable.dart';

import '../../domain/entities/profile_data.dart';

/// States the Profile screen can be in.
sealed class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

/// Before the first load has been triggered.
class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

class ProfileLoaded extends ProfileState {
  const ProfileLoaded(this.data);

  final ProfileData data;

  @override
  List<Object?> get props => [data];
}

class ProfileError extends ProfileState {
  const ProfileError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
