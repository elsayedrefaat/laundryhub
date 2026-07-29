import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entities/saved_address.dart';

/// Source of the signed-in user's saved addresses.
abstract class AddressesRepository {
  Future<Either<Failure, List<SavedAddress>>> getAddresses();

  /// The address currently marked default, or `null` if none is set —
  /// e.g. used to source a real address id for order submission on a
  /// screen with no address-picker UI of its own.
  Future<Either<Failure, SavedAddress?>> getDefaultAddress();

  /// Adds a new address, or — when [id] matches an existing address —
  /// updates it in place. Returns the full, updated address list.
  ///
  /// When [isDefault] is `true`, every other saved address has its own
  /// `isDefault` cleared, so at most one address is ever the default.
  Future<Either<Failure, List<SavedAddress>>> saveAddress({
    String? id,
    required String label,
    required String streetAddress,
    required String city,
    bool isDefault = false,
  });

  /// Removes [id], returning the full, updated address list.
  Future<Either<Failure, List<SavedAddress>>> deleteAddress(String id);

  /// Marks [id] as the default address (clearing any previous default),
  /// returning the full, updated address list.
  Future<Either<Failure, List<SavedAddress>>> setDefaultAddress(String id);
}
