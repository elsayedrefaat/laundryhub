import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../../orders/data/mappers/order_mapper.dart';
import '../../../orders/domain/entities/tracked_order.dart';
import '../../domain/entities/bag_option.dart';
import '../../domain/entities/pricing_settings.dart';
import '../../domain/entities/schedule_slot.dart';
import '../../domain/entities/service_option.dart';
import '../../domain/entities/special_item.dart';
import '../../domain/repositories/create_order_repository.dart';
import '../datasources/create_order_datasource.dart';
import '../models/bag_option_model.dart';
import '../models/pricing_settings_model.dart';
import '../models/service_option_model.dart';
import '../models/special_item_model.dart';

/// [CreateOrderRepository] backed by Supabase — direct table reads for the
/// catalog/pricing config, and the `validate_promo`/`create_order` Edge
/// Functions for anything server-priced.
class SupabaseCreateOrderRepository with SupabaseFailureMapper implements CreateOrderRepository {
  SupabaseCreateOrderRepository(this._datasource);

  final CreateOrderDatasource _datasource;

  // Services/bags/special items/pricing are admin-managed reference data —
  // re-fetched from Supabase every time a user enters the Create Order flow
  // (once per step, per visit) even though it's almost always unchanged
  // since the last fetch. A short TTL cache (this repository is a lazy
  // singleton, so it lives for the app's session) avoids the redundant
  // round-trip for the common case — re-entering the flow shortly after
  // leaving it — while still picking up an admin's catalog/pricing change
  // within a few minutes rather than only on app restart.
  static const _catalogTtl = Duration(minutes: 5);
  final _serviceOptionsCache = _Cached<List<ServiceOptionModel>>(_catalogTtl);
  final _bagOptionsCache = _Cached<List<BagOptionModel>>(_catalogTtl);
  final _specialItemsCache = _Cached<List<SpecialItemModel>>(_catalogTtl);
  final _pricingSettingsCache = _Cached<PricingSettingsModel>(_catalogTtl);

  @override
  Future<Either<Failure, List<ServiceOption>>> getServiceOptions() {
    return guard(() async {
      final models = await _serviceOptionsCache.get(_datasource.getServiceOptions);
      return Right([for (final model in models) model.toServiceOption()]);
    });
  }

  @override
  Future<Either<Failure, List<BagOption>>> getBagOptions() {
    return guard(() async {
      final models = await _bagOptionsCache.get(_datasource.getBagOptions);
      return Right([for (final model in models) model.toBagOption()]);
    });
  }

  @override
  Future<Either<Failure, List<SpecialItem>>> getSpecialItems() {
    return guard(() async {
      final models = await _specialItemsCache.get(_datasource.getSpecialItems);
      return Right([for (final model in models) model.toSpecialItem()]);
    });
  }

  @override
  Future<Either<Failure, PricingSettings>> getPricingSettings() {
    return guard(() async {
      final model = await _pricingSettingsCache.get(_datasource.getPricingSettings);
      return Right(model.toPricingSettings());
    });
  }

  @override
  Future<Either<Failure, double>> validatePromoCode({
    required String code,
    String? bagId,
    List<SpecialItem> specialItems = const [],
  }) {
    return guard(() async {
      final data = await _datasource.validatePromo(
        code: code,
        bagSlug: bagId,
        specialItems: _specialItemsPayload(specialItems),
      );
      final isValid = data['valid'] == true;
      final message = data['message'] as String?;
      if (!isValid) {
        return Left(UnexpectedFailure(message ?? 'This promo code is invalid or has expired.'));
      }
      return Right((data['discount_amount'] as num).toDouble());
    });
  }

  @override
  Future<Either<Failure, TrackedOrder>> submitOrder({
    required String pickupAddressId,
    required String deliveryAddressId,
    required String serviceId,
    required String bagId,
    required List<SpecialItem> specialItems,
    required ScheduleSlot pickup,
    required ScheduleSlot delivery,
    String? promoCode,
  }) {
    return guard(() async {
      final data = await _datasource.submitOrder(
        pickupAddressId: pickupAddressId,
        deliveryAddressId: deliveryAddressId,
        serviceSlug: serviceId,
        bagSlug: bagId,
        specialItems: _specialItemsPayload(specialItems),
        pickupDate: _isoDate(pickup.date),
        pickupPeriod: pickup.period.name,
        deliveryDate: _isoDate(delivery.date),
        deliveryPeriod: delivery.period.name,
        promoCode: (promoCode == null || promoCode.trim().isEmpty) ? null : promoCode,
      );
      return Right(_toTrackedOrder(data));
    });
  }

  List<Map<String, dynamic>> _specialItemsPayload(List<SpecialItem> items) {
    return [
      for (final item in items)
        if (item.quantity > 0) {'slug': item.id, 'quantity': item.quantity},
    ];
  }

  String _isoDate(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  /// Maps `create_order`'s `{order: {...}, items: [...]}` response onto the
  /// existing [TrackedOrder] entity. `items` stays empty here — matching
  /// every other in-transit order, the live-tracking screen shows no price
  /// breakdown (see [TrackedOrder.items]'s doc comment).
  TrackedOrder _toTrackedOrder(Map<String, dynamic> data) {
    final order = Map<String, dynamic>.from(data['order'] as Map);
    final items = ((data['items'] as List?) ?? const [])
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList();
    final status = order['status'] as String;

    return TrackedOrder(
      orderNumber: order['order_number'] as String,
      title: (order['carrier_label'] as String?) ?? 'Cleanzy Express',
      statusLabel: OrderMapper.statusLabel(status),
      status: OrderMapper.mapStatus(status),
      timeline: OrderMapper.buildTimeline(currentStatus: status, statusEvents: const []),
      etaLabel: order['eta_label'] as String?,
      serviceSummaryLabel: OrderMapper.serviceSummaryLabel(items),
      shipping: (order['shipping_fee'] as num).toDouble(),
      tax: (order['tax_amount'] as num).toDouble(),
    );
  }
}

/// A single cached value with a time-to-live, refetched on first access and
/// whenever [_ttl] has elapsed since the last successful fetch. A failed
/// [fetch] is never cached — the exception propagates (to be handled by the
/// caller's own [SupabaseFailureMapper.guard]) and the next call retries.
class _Cached<T> {
  _Cached(this._ttl);

  final Duration _ttl;
  T? _value;
  DateTime? _fetchedAt;

  Future<T> get(Future<T> Function() fetch) async {
    final value = _value;
    final fetchedAt = _fetchedAt;
    if (value != null && fetchedAt != null && DateTime.now().difference(fetchedAt) < _ttl) {
      return value;
    }
    final fresh = await fetch();
    _value = fresh;
    _fetchedAt = DateTime.now();
    return fresh;
  }
}
