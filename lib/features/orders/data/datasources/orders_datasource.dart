import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/network/rpc_response.dart';
import '../../../../core/supabase/supabase_constants.dart';

/// Contract for reading the signed-in user's orders and rating a delivered
/// one.
abstract interface class OrdersDatasource {
  /// The current, still-in-transit order (if any) — most recent first.
  Future<Map<String, dynamic>?> getActiveOrder(String userId);

  /// Past (delivered/cancelled) orders, newest first, capped at [limit] —
  /// a bounded, ordered page rather than an unbounded table scan.
  Future<List<Map<String, dynamic>>> getHistoryOrders(String userId, {int limit = 50});

  /// Resolves a human-facing order number to its row id, or `null` if no
  /// such order exists for this user — `submit_order_rating` addresses
  /// orders by id, not by [orderNumber].
  Future<String?> getOrderIdByNumber(String orderNumber);

  Future<void> submitRating({required String orderId, required int stars});

  /// Fetches one order by id, with every embedded relation either mapping
  /// might need (used right after [submitRating], since the RPC's own
  /// response is just the rating row, not the full order; also used to
  /// resolve an order-linked notification's target regardless of that
  /// order's current status).
  Future<Map<String, dynamic>?> getOrderById(String orderId);
}

/// [OrdersDatasource] backed by Supabase: direct table reads (governed by
/// RLS — a user only ever sees their own orders) embedding `order_items` /
/// `order_status_events` / `order_ratings` in the same query instead of
/// fetching them separately per order (avoids N+1), and the
/// `submit_order_rating` Edge Function for the one write this feature does.
class SupabaseOrdersDatasource implements OrdersDatasource {
  SupabaseOrdersDatasource(this._client);

  final SupabaseClient _client;

  static const _activeColumns =
      'order_number, status, carrier_label, eta_label, shipping_fee, tax_amount, completed_at, created_at, '
      'order_status_events(status, created_at)';

  static const _historyColumns =
      'order_number, status, carrier_label, eta_label, shipping_fee, tax_amount, completed_at, created_at, '
      'order_items(kind, label, quantity, line_total), order_ratings(stars)';

  @override
  Future<Map<String, dynamic>?> getActiveOrder(String userId) async {
    final rows = await _client
        .from(SupabaseConstants.ordersTable)
        .select(_activeColumns)
        .eq('user_id', userId)
        .neq('status', 'delivered')
        .neq('status', 'cancelled')
        .order('created_at', ascending: false)
        .limit(1);
    return rows.isEmpty ? null : Map<String, dynamic>.from(rows.first);
  }

  @override
  Future<List<Map<String, dynamic>>> getHistoryOrders(String userId, {int limit = 50}) async {
    final rows = await _client
        .from(SupabaseConstants.ordersTable)
        .select(_historyColumns)
        .eq('user_id', userId)
        .inFilter('status', ['delivered', 'cancelled'])
        .order('created_at', ascending: false)
        .limit(limit);
    return [for (final row in rows) Map<String, dynamic>.from(row)];
  }

  @override
  Future<String?> getOrderIdByNumber(String orderNumber) async {
    final row = await _client
        .from(SupabaseConstants.ordersTable)
        .select('id')
        .eq('order_number', orderNumber)
        .maybeSingle();
    return row?['id'] as String?;
  }

  @override
  Future<void> submitRating({required String orderId, required int stars}) async {
    final response = await _client.functions.invoke(
      SupabaseConstants.fnSubmitOrderRating,
      body: {'order_id': orderId, 'stars': stars},
    );
    RpcResponse.ensureSuccess(response.data);
  }

  @override
  Future<Map<String, dynamic>?> getOrderById(String orderId) async {
    final row = await _client
        .from(SupabaseConstants.ordersTable)
        .select('id, $_historyColumns, order_status_events(status, created_at)')
        .eq('id', orderId)
        .maybeSingle();
    return row == null ? null : Map<String, dynamic>.from(row);
  }
}
