import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/supabase/supabase_constants.dart';
import '../models/profile_model.dart';

/// Contract for reading and updating the signed-in user's `profiles` row.
abstract interface class ProfileDatasource {
  /// The current user's profile, or `null` if unauthenticated / not found.
  Future<ProfileModel?> getCurrentProfile();

  Future<ProfileModel?> getProfileById(String userId);

  /// Updates the editable identity fields (name, email).
  Future<ProfileModel> updateProfile({
    required String userId,
    required String name,
    required String email,
  });

  Future<ProfileModel> updateLanguage({required String userId, required String language});

  Future<ProfileModel> updateNotifications({required String userId, required bool enabled});

  Future<ProfileModel> updateSecurity({required String userId, required bool twoFactorEnabled});
}

/// [ProfileDatasource] backed by the Supabase `profiles` table. Row access is
/// governed by RLS (owner-or-admin), so callers only ever see permitted rows.
class SupabaseProfileDatasource implements ProfileDatasource {
  SupabaseProfileDatasource(this._client);

  final SupabaseClient _client;

  SupabaseQueryBuilder get _table => _client.from(SupabaseConstants.profilesTable);

  @override
  Future<ProfileModel?> getCurrentProfile() {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return Future.value(null);
    return getProfileById(userId);
  }

  @override
  Future<ProfileModel?> getProfileById(String userId) async {
    final row = await _table.select().eq('id', userId).maybeSingle();
    return row == null ? null : ProfileModel.fromMap(row);
  }

  @override
  Future<ProfileModel> updateProfile({
    required String userId,
    required String name,
    required String email,
  }) async {
    final row = await _table
        .update({'full_name': name, 'email': email})
        .eq('id', userId)
        .select()
        .single();
    return ProfileModel.fromMap(row);
  }

  @override
  Future<ProfileModel> updateLanguage({required String userId, required String language}) async {
    final row = await _table.update({'language': language}).eq('id', userId).select().single();
    return ProfileModel.fromMap(row);
  }

  @override
  Future<ProfileModel> updateNotifications({required String userId, required bool enabled}) async {
    final row = await _table
        .update({'notifications_enabled': enabled})
        .eq('id', userId)
        .select()
        .single();
    return ProfileModel.fromMap(row);
  }

  @override
  Future<ProfileModel> updateSecurity({
    required String userId,
    required bool twoFactorEnabled,
  }) async {
    final row = await _table
        .update({'two_factor_enabled': twoFactorEnabled})
        .eq('id', userId)
        .select()
        .single();
    return ProfileModel.fromMap(row);
  }
}
