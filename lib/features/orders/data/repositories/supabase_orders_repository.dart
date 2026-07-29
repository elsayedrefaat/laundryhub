import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../domain/entities/orders_data.dart';
import '../../domain/entities/tracked_order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_datasource.dart';
import '../mappers/order_mapper.dart';

/// [OrdersRepository] backed by Supabase.
class SupabaseOrdersRepository with SupabaseFailureMapper implements OrdersRepository {
  SupabaseOrdersRepository(this._datasource, this._client);

  final OrdersDatasource _datasource;
  final SupabaseClient _client;

  String? get _uid => _client.auth.currentUser?.id;

  @override
  Future<Either<Failure, OrdersData>> getOrders() {
    return guard(() async {
      final uid = _uid;
      if (uid == null) return const Left(UnexpectedFailure('You are not signed in.'));

      final results = await Future.wait([
        _datasource.getActiveOrder(uid),
        _datasource.getHistoryOrders(uid),
      ]);
      final activeRow = results[0] as Map<String, dynamic>?;
      final historyRows = results[1]! as List<Map<String, dynamic>>;

      return Right(
        OrdersData(
          activeOrder: activeRow == null ? null : _mapActive(activeRow),
          historyOrders: [for (final row in historyRows) _mapHistory(row)],
        ),
      );
    });
  }

  @override
  Future<Either<Failure, TrackedOrder>> submitRating({
    required String orderNumber,
    required int rating,
  }) {
    return guard(() async {
      final orderId = await _datasource.getOrderIdByNumber(orderNumber);
      if (orderId == null) return const Left(UnexpectedFailure('Order not found.'));

      await _datasource.submitRating(orderId: orderId, stars: rating);

      final row = await _datasource.getOrderById(orderId);
      if (row == null) return const Left(UnexpectedFailure('Order not found.'));
      return Right(_mapHistory(row));
    });
  }

  @override
  Future<Either<Failure, TrackedOrder>> getOrderById(String id) {
    return guard(() async {
      final row = await _datasource.getOrderById(id);
      if (row == null) return const Left(UnexpectedFailure('This order could no longer be found.'));

      final status = row['status'] as String;
      final isActive = status != 'delivered' && status != 'cancelled';
      return Right(isActive ? _mapActive(row) : _mapHistory(row));
    });
  }

  TrackedOrder _mapActive(Map<String, dynamic> row) {
    final status = row['status'] as String;
    final events = _embeddedList(row['order_status_events']);

    return TrackedOrder(
      orderNumber: row['order_number'] as String,
      title: (row['carrier_label'] as String?) ?? 'Cleanzy Express',
      statusLabel: OrderMapper.statusLabel(status),
      status: OrderMapper.mapStatus(status),
      timeline: OrderMapper.buildTimeline(currentStatus: status, statusEvents: events),
      etaLabel: row['eta_label'] as String?,
      shipping: (row['shipping_fee'] as num).toDouble(),
      tax: (row['tax_amount'] as num).toDouble(),
    );
  }

  TrackedOrder _mapHistory(Map<String, dynamic> row) {
    final status = row['status'] as String;
    final itemRows = _embeddedList(row['order_items']);
    final ratingRows = _embeddedList(row['order_ratings']);
    final rating = ratingRows.isEmpty ? null : ratingRows.first['stars'] as int?;

    final completedAtRaw = row['completed_at'] as String?;
    final dateForLabels = completedAtRaw != null
        ? DateTime.parse(completedAtRaw)
        : DateTime.parse(row['created_at'] as String);

    return TrackedOrder(
      orderNumber: row['order_number'] as String,
      title: (row['carrier_label'] as String?) ?? 'Cleanzy Express',
      statusLabel: OrderMapper.statusLabel(status),
      status: OrderMapper.mapStatus(status),
      timeline: const [],
      historyDateLabel: OrderMapper.shortDateLabel(dateForLabels),
      completedAtLabel: OrderMapper.fullDateTimeLabel(dateForLabels),
      serviceSummaryLabel: OrderMapper.serviceSummaryLabel(itemRows),
      items: OrderMapper.buildLineItems(itemRows),
      shipping: (row['shipping_fee'] as num).toDouble(),
      tax: (row['tax_amount'] as num).toDouble(),
      rating: rating,
    );
  }

  /// Postgrest hands back an embedded relation as a `List` even when it's
  /// really one-to-one (e.g. `order_ratings`) — normalized here to a typed
  /// list of maps so callers don't each re-handle the raw shape.
  List<Map<String, dynamic>> _embeddedList(dynamic value) {
    if (value is! List) return const [];
    return [for (final row in value) Map<String, dynamic>.from(row as Map)];
  }
}
