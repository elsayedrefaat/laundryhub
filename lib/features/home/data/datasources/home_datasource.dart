import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/supabase/supabase_constants.dart';

/// Contract for the raw reads behind the Home screen: the user's current
/// active order, recent delivered orders (for Quick Reorder), the service
/// catalog's icon keys, and the highest-priority active promotional banner.
///
/// Deliberately separate from `OrdersDatasource` — Home's active-order and
/// quick-reorder cards need a different column projection (pickup
/// date/period; item catalog slugs) than the Orders screen's richer
/// tracking view, so sharing that datasource would mean over-fetching or
/// under-fetching on one side.
abstract interface class HomeDatasource {
  /// The current, still-in-transit order (if any), most recent first.
  Future<Map<String, dynamic>?> getActiveOrder(String userId);

  /// The most recent delivered orders (candidates for "Quick Reorder"),
  /// each with its `order_items` embedded — newest first, capped at [limit].
  Future<List<Map<String, dynamic>>> getRecentDeliveredOrders(String userId, {int limit = 2});

  /// `{service slug: icon_key}` for every active service — used to pick a
  /// Quick Reorder card's icon from the past order's service slug.
  Future<Map<String, String>> getServiceIconKeys();

  /// The single highest-priority currently-active banner, or `null` if none
  /// — RLS already restricts rows to `is_active` ones within their
  /// scheduled window, so no extra filtering is needed here.
  Future<Map<String, dynamic>?> getActiveBanner();
}

class SupabaseHomeDatasource implements HomeDatasource {
  SupabaseHomeDatasource(this._client);

  final SupabaseClient _client;

  @override
  Future<Map<String, dynamic>?> getActiveOrder(String userId) async {
    final rows = await _client
        .from(SupabaseConstants.ordersTable)
        .select('order_number, status, pickup_date, pickup_period, created_at')
        .eq('user_id', userId)
        .neq('status', 'delivered')
        .neq('status', 'cancelled')
        .order('created_at', ascending: false)
        .limit(1);
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }

  @override
  Future<List<Map<String, dynamic>>> getRecentDeliveredOrders(
    String userId, {
    int limit = 2,
  }) async {
    final rows = await _client
        .from(SupabaseConstants.ordersTable)
        .select('id, created_at, order_items(kind, catalog_slug, label, quantity, line_total)')
        .eq('user_id', userId)
        .eq('status', 'delivered')
        .order('created_at', ascending: false)
        .limit(limit);
    return [for (final row in rows) Map<String, dynamic>.from(row)];
  }

  @override
  Future<Map<String, String>> getServiceIconKeys() async {
    final rows = await _client
        .from(SupabaseConstants.servicesTable)
        .select('slug, icon_key')
        .eq('is_active', true);
    return {for (final row in rows) row['slug'] as String: row['icon_key'] as String? ?? ''};
  }

  @override
  Future<Map<String, dynamic>?> getActiveBanner() async {
    final rows = await _client
        .from(SupabaseConstants.bannersTable)
        .select('title, subtitle')
        .order('sort_order')
        .limit(1);
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }
}
