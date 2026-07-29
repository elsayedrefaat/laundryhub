import 'package:equatable/equatable.dart';

import '../../domain/entities/saved_address.dart';

/// States the Saved Addresses screen can be in.
sealed class AddressesState extends Equatable {
  const AddressesState();

  @override
  List<Object?> get props => [];
}

/// Before the first load has been triggered.
class AddressesInitial extends AddressesState {
  const AddressesInitial();
}

class AddressesLoading extends AddressesState {
  const AddressesLoading();
}

class AddressesLoaded extends AddressesState {
  const AddressesLoaded(this.addresses);

  final List<SavedAddress> addresses;

  @override
  List<Object?> get props => [addresses];
}

class AddressesError extends AddressesState {
  const AddressesError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
