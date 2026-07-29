import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../orders/domain/entities/tracked_order.dart';
import '../entities/schedule_slot.dart';
import '../entities/special_item.dart';
import '../repositories/create_order_repository.dart';

class SubmitOrderParams extends Equatable {
  const SubmitOrderParams({
    required this.pickupAddressId,
    required this.deliveryAddressId,
    required this.serviceId,
    required this.bagId,
    required this.specialItems,
    required this.pickup,
    required this.delivery,
    this.promoCode,
  });

  final String pickupAddressId;
  final String deliveryAddressId;
  final String serviceId;
  final String bagId;
  final List<SpecialItem> specialItems;
  final ScheduleSlot pickup;
  final ScheduleSlot delivery;
  final String? promoCode;

  @override
  List<Object?> get props => [
    pickupAddressId,
    deliveryAddressId,
    serviceId,
    bagId,
    specialItems,
    pickup,
    delivery,
    promoCode,
  ];
}

class SubmitOrder implements UseCase<TrackedOrder, SubmitOrderParams> {
  const SubmitOrder(this._repository);

  final CreateOrderRepository _repository;

  @override
  Future<Either<Failure, TrackedOrder>> call(SubmitOrderParams params) {
    return _repository.submitOrder(
      pickupAddressId: params.pickupAddressId,
      deliveryAddressId: params.deliveryAddressId,
      serviceId: params.serviceId,
      bagId: params.bagId,
      specialItems: params.specialItems,
      pickup: params.pickup,
      delivery: params.delivery,
      promoCode: params.promoCode,
    );
  }
}
