import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/saved_address.dart';
import '../repositories/addresses_repository.dart';

class SaveAddressParams extends Equatable {
  const SaveAddressParams({
    this.id,
    required this.label,
    required this.streetAddress,
    required this.city,
    this.isDefault = false,
  });

  /// `null` when adding a new address; set to an existing address's id when
  /// editing it in place.
  final String? id;

  final String label;
  final String streetAddress;
  final String city;
  final bool isDefault;

  @override
  List<Object?> get props => [id, label, streetAddress, city, isDefault];
}

class SaveAddress implements UseCase<List<SavedAddress>, SaveAddressParams> {
  const SaveAddress(this._repository);

  final AddressesRepository _repository;

  @override
  Future<Either<Failure, List<SavedAddress>>> call(SaveAddressParams params) {
    return _repository.saveAddress(
      id: params.id,
      label: params.label,
      streetAddress: params.streetAddress,
      city: params.city,
      isDefault: params.isDefault,
    );
  }
}
