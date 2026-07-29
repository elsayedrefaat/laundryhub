import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../orders/domain/entities/tracked_order.dart';
import '../entities/bag_option.dart';
import '../entities/pricing_settings.dart';
import '../entities/schedule_slot.dart';
import '../entities/service_option.dart';
import '../entities/special_item.dart';

/// Source of the Create Order flow's catalog data, pricing config, promo
/// validation, and order submission.
abstract class CreateOrderRepository {
  Future<Either<Failure, List<ServiceOption>>> getServiceOptions();

  Future<Either<Failure, List<BagOption>>> getBagOptions();

  Future<Either<Failure, List<SpecialItem>>> getSpecialItems();

  /// The server-owned shipping fee + tax rate used for the Review step's
  /// estimate (`app_settings`).
  Future<Either<Failure, PricingSettings>> getPricingSettings();

  /// Validates a promo code against the given cart (needed for percentage
  /// discounts, which are computed against a server-side subtotal), returning
  /// the flat discount amount if valid.
  Future<Either<Failure, double>> validatePromoCode({
    required String code,
    String? bagId,
    List<SpecialItem> specialItems = const [],
  });

  /// Places the order, returning the created, trackable order.
  Future<Either<Failure, TrackedOrder>> submitOrder({
    required String pickupAddressId,
    required String deliveryAddressId,
    required String serviceId,
    required String bagId,
    required List<SpecialItem> specialItems,
    required ScheduleSlot pickup,
    required ScheduleSlot delivery,
    String? promoCode,
  });
}
