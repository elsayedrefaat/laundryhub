import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/rpc_response.dart';
import '../../../../core/supabase/supabase_constants.dart';
import '../models/address_model.dart';

/// Contract for reading and writing the signed-in user's `addresses` rows.
abstract interface class AddressesDatasource {
  Future<List<AddressModel>> getAddresses(String userId);

  Future<AddressModel?> getDefaultAddress(String userId);

  Future<AddressModel> createAddress({
    required String userId,
    required String label,
    required String streetAddress,
    required String city,
    required bool isDefault,
  });

  Future<AddressModel> updateAddress({
    required String id,
    required String userId,
    required String label,
    required String streetAddress,
    required String city,
    required bool isDefault,
  });

  /// Soft-deletes (sets `deleted_at`) rather than a hard `DELETE` — matches
  /// the schema's own convention (the "one default per user" unique index
  /// and `create_order`'s own address validation both key off
  /// `deleted_at is null`, not row existence).
  Future<void> deleteAddress({required String id, required String userId});

  Future<AddressModel> setDefaultAddress({required String id, required String userId});
}

/// [AddressesDatasource] backed by Supabase. Every write scopes to
/// `user_id` explicitly (defense in depth alongside RLS, matching the
/// other Supabase-backed repositories in this app).
class SupabaseAddressesDatasource implements AddressesDatasource {
  SupabaseAddressesDatasource(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _table => _client.from(SupabaseConstants.addressesTable);

  static const _columns = 'id, label, street_address, city, is_default';

  @override
  Future<List<AddressModel>> getAddresses(String userId) async {
    final rows = await _table
        .select(_columns)
        .eq('user_id', userId)
        .isFilter('deleted_at', null)
        .order('is_default', ascending: false)
        .order('created_at');
    return [for (final row in rows) AddressModel.fromMap(row)];
  }

  @override
  Future<AddressModel?> getDefaultAddress(String userId) async {
    final row = await _table
        .select(_columns)
        .eq('user_id', userId)
        .eq('is_default', true)
        .isFilter('deleted_at', null)
        .maybeSingle();
    return row == null ? null : AddressModel.fromMap(row);
  }

  /// New rows are always inserted as non-default first (never a conflict),
  /// then handed to [setDefaultAddress] — the one place that clears a
  /// previous default and sets a new one — when [isDefault] is requested.
  @override
  Future<AddressModel> createAddress({
    required String userId,
    required String label,
    required String streetAddress,
    required String city,
    required bool isDefault,
  }) async {
    final row = await _table
        .insert({
          'user_id': userId,
          'label': label,
          'street_address': streetAddress,
          'city': city,
          'is_default': false,
        })
        .select(_columns)
        .single();
    final model = AddressModel.fromMap(row);
    return isDefault ? setDefaultAddress(id: model.id, userId: userId) : model;
  }

  /// Updates the editable fields only; when [isDefault] is requested, the
  /// actual default switch is delegated to [setDefaultAddress] — the one
  /// place that clears a previous default and sets a new one — rather than
  /// writing `is_default` here too.
  @override
  Future<AddressModel> updateAddress({
    required String id,
    required String userId,
    required String label,
    required String streetAddress,
    required String city,
    required bool isDefault,
  }) async {
    final row = await _table
        .update({
          'label': label,
          'street_address': streetAddress,
          'city': city,
          if (!isDefault) 'is_default': false,
        })
        .eq('id', id)
        .eq('user_id', userId)
        .select(_columns)
        .single();
    return isDefault ? setDefaultAddress(id: id, userId: userId) : AddressModel.fromMap(row);
  }

  @override
  Future<void> deleteAddress({required String id, required String userId}) async {
    await _table
        .update({'deleted_at': DateTime.now().toUtc().toIso8601String()})
        .eq('id', id)
        .eq('user_id', userId);
  }

  /// Calls the `set_default_address` RPC — clearing the previous default and
  /// setting the new one happen inside a single server-side transaction, so
  /// a dropped connection can never leave [userId] with zero defaults (the
  /// failure mode two separate client writes had).
  @override
  Future<AddressModel> setDefaultAddress({required String id, required String userId}) async {
    final response = await _client.rpc<dynamic>(
      'set_default_address',
      params: {'p_address_id': id},
    );
    // Shared parser for the direct-RPC `{ok, data}` envelope; on `{ok:false}`
    // it throws a PostgrestException the repository's SupabaseFailureMapper
    // converts into a user-safe Failure.
    return AddressModel.fromMap(RpcResponse.rpcDataMap(response));
  }
}
