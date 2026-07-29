import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../domain/entities/saved_address.dart';
import '../../domain/repositories/addresses_repository.dart';
import '../datasources/addresses_datasource.dart';

/// [AddressesRepository] backed by Supabase.
class SupabaseAddressesRepository with SupabaseFailureMapper implements AddressesRepository {
  SupabaseAddressesRepository(this._datasource, this._client);

  final AddressesDatasource _datasource;
  final SupabaseClient _client;

  String? get _uid => _client.auth.currentUser?.id;

  @override
  Future<Either<Failure, List<SavedAddress>>> getAddresses() {
    return guard(() async {
      final uid = _uid;
      if (uid == null) return const Left(UnexpectedFailure('You are not signed in.'));
      return Right(await _fetchAll(uid));
    });
  }

  @override
  Future<Either<Failure, SavedAddress?>> getDefaultAddress() {
    return guard(() async {
      final uid = _uid;
      if (uid == null) return const Left(UnexpectedFailure('You are not signed in.'));
      final model = await _datasource.getDefaultAddress(uid);
      return Right(model?.toSavedAddress());
    });
  }

  @override
  Future<Either<Failure, List<SavedAddress>>> saveAddress({
    String? id,
    required String label,
    required String streetAddress,
    required String city,
    bool isDefault = false,
  }) {
    return guard(() async {
      final uid = _uid;
      if (uid == null) return const Left(UnexpectedFailure('You are not signed in.'));

      if (id == null) {
        await _datasource.createAddress(
          userId: uid,
          label: label,
          streetAddress: streetAddress,
          city: city,
          isDefault: isDefault,
        );
      } else {
        await _datasource.updateAddress(
          id: id,
          userId: uid,
          label: label,
          streetAddress: streetAddress,
          city: city,
          isDefault: isDefault,
        );
      }
      return Right(await _fetchAll(uid));
    });
  }

  @override
  Future<Either<Failure, List<SavedAddress>>> deleteAddress(String id) {
    return guard(() async {
      final uid = _uid;
      if (uid == null) return const Left(UnexpectedFailure('You are not signed in.'));
      await _datasource.deleteAddress(id: id, userId: uid);
      return Right(await _fetchAll(uid));
    });
  }

  @override
  Future<Either<Failure, List<SavedAddress>>> setDefaultAddress(String id) {
    return guard(() async {
      final uid = _uid;
      if (uid == null) return const Left(UnexpectedFailure('You are not signed in.'));
      await _datasource.setDefaultAddress(id: id, userId: uid);
      return Right(await _fetchAll(uid));
    });
  }

  Future<List<SavedAddress>> _fetchAll(String uid) async {
    final models = await _datasource.getAddresses(uid);
    return [for (final model in models) model.toSavedAddress()];
  }
}
