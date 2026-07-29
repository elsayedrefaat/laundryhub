import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_saved_addresses.dart';
import '../../domain/usecases/save_address.dart';
import 'addresses_state.dart';

class AddressesCubit extends Cubit<AddressesState> {
  AddressesCubit(this._getSavedAddresses, this._saveAddress) : super(const AddressesInitial());

  final GetSavedAddresses _getSavedAddresses;
  final SaveAddress _saveAddress;

  Future<void> load() async {
    emit(const AddressesLoading());
    final result = await _getSavedAddresses(const NoParams());
    result.match(
      (failure) => emit(AddressesError(failure.message)),
      (addresses) => emit(AddressesLoaded(addresses)),
    );
  }

  /// Adds a new address (or updates an existing one, when [id] is set),
  /// then reloads the list from the resulting state.
  ///
  /// Returns whether the save succeeded, so the form screen can decide
  /// whether to pop.
  Future<bool> saveAddress({
    String? id,
    required String label,
    required String streetAddress,
    required String city,
    bool isDefault = false,
  }) async {
    final result = await _saveAddress(
      SaveAddressParams(
        id: id,
        label: label,
        streetAddress: streetAddress,
        city: city,
        isDefault: isDefault,
      ),
    );
    return result.match(
      (failure) {
        emit(AddressesError(failure.message));
        return false;
      },
      (addresses) {
        emit(AddressesLoaded(addresses));
        return true;
      },
    );
  }
}
