import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/supabase/supabase_constants.dart';

/// Contract for reading the signed-in user's `notifications` rows.
abstract interface class NotificationsDatasource {
  /// Newest first, capped at [limit] — a bounded, ordered page rather than
  /// an unbounded table scan.
  Future<List<Map<String, dynamic>>> getNotifications(String userId, {int limit = 50});

  Future<void> markAsRead({required String id, required String userId});
}

/// [NotificationsDatasource] backed by Supabase — RLS already restricts
/// rows to the signed-in user's own (or an admin's), so no extra filtering
/// beyond `user_id` is required for correctness, but it's still applied
/// explicitly for a tighter, indexed query.
class SupabaseNotificationsDatasource implements NotificationsDatasource {
  SupabaseNotificationsDatasource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Map<String, dynamic>>> getNotifications(String userId, {int limit = 50}) async {
    final rows = await _client
        .from(SupabaseConstants.notificationsTable)
        .select('id, type_key, title, description, is_read, target_type, target_id, created_at')
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(limit);
    return [for (final row in rows) Map<String, dynamic>.from(row)];
  }

  @override
  Future<void> markAsRead({required String id, required String userId}) async {
    await _client
        .from(SupabaseConstants.notificationsTable)
        .update({'is_read': true})
        .eq('id', id)
        .eq('user_id', userId);
  }
}
