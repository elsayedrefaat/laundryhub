import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/create_order/domain/entities/bag_option.dart';
import 'package:laundry_app/features/create_order/domain/entities/pricing_settings.dart';
import 'package:laundry_app/features/create_order/domain/entities/schedule_slot.dart';
import 'package:laundry_app/features/create_order/domain/entities/service_option.dart';
import 'package:laundry_app/features/create_order/domain/entities/special_item.dart';
import 'package:laundry_app/features/create_order/domain/repositories/create_order_repository.dart';
import 'package:laundry_app/features/create_order/domain/usecases/get_bag_options.dart';
import 'package:laundry_app/features/create_order/domain/usecases/get_pricing_settings.dart';
import 'package:laundry_app/features/create_order/domain/usecases/get_service_options.dart';
import 'package:laundry_app/features/create_order/domain/usecases/get_special_items.dart';
import 'package:laundry_app/features/create_order/domain/usecases/submit_order.dart';
import 'package:laundry_app/features/create_order/domain/usecases/validate_promo_code.dart';
import 'package:laundry_app/features/orders/domain/entities/order_status.dart';
import 'package:laundry_app/features/orders/domain/entities/tracked_order.dart';
import 'package:mocktail/mocktail.dart';

class MockCreateOrderRepository extends Mock implements CreateOrderRepository {}

void main() {
  late MockCreateOrderRepository repository;

  setUp(() {
    repository = MockCreateOrderRepository();
  });

  test('GetServiceOptions delegates to CreateOrderRepository.getServiceOptions', () async {
    const options = [
      ServiceOption(
        id: 'wash-and-iron',
        iconType: ServiceIconType.washAndIron,
        title: 'Wash & Iron',
        subtitle: 'Cleaned & Pressed',
      ),
    ];
    when(() => repository.getServiceOptions()).thenAnswer((_) async => const Right(options));

    final result = await GetServiceOptions(repository)(const NoParams());

    expect(result, const Right<Failure, List<ServiceOption>>(options));
    verify(() => repository.getServiceOptions()).called(1);
  });

  test('GetBagOptions delegates to CreateOrderRepository.getBagOptions', () async {
    const options = [
      BagOption(id: 'medium', title: 'Medium Bag', subtitle: '10 - 15 Items Included', price: 25),
    ];
    when(() => repository.getBagOptions()).thenAnswer((_) async => const Right(options));

    final result = await GetBagOptions(repository)(const NoParams());

    expect(result, const Right<Failure, List<BagOption>>(options));
    verify(() => repository.getBagOptions()).called(1);
  });

  test('GetSpecialItems delegates to CreateOrderRepository.getSpecialItems', () async {
    const items = [SpecialItem(id: 'blanket', name: 'Blanket', price: 8)];
    when(() => repository.getSpecialItems()).thenAnswer((_) async => const Right(items));

    final result = await GetSpecialItems(repository)(const NoParams());

    expect(result, const Right<Failure, List<SpecialItem>>(items));
    verify(() => repository.getSpecialItems()).called(1);
  });

  test('GetPricingSettings delegates to CreateOrderRepository.getPricingSettings', () async {
    const settings = PricingSettings(shipping: 30, taxRate: 0.14);
    when(() => repository.getPricingSettings()).thenAnswer((_) async => const Right(settings));

    final result = await GetPricingSettings(repository)(const NoParams());

    expect(result, const Right<Failure, PricingSettings>(settings));
    verify(() => repository.getPricingSettings()).called(1);
  });

  test(
    'ValidatePromoCode delegates to CreateOrderRepository.validatePromoCode with the code and cart context',
    () async {
      const items = [SpecialItem(id: 'blanket', name: 'Blanket', price: 8, quantity: 1)];
      when(
        () => repository.validatePromoCode(code: 'SAVE20', bagId: 'medium', specialItems: items),
      ).thenAnswer((_) async => const Right(20));

      final result = await ValidatePromoCode(repository)(
        const ValidatePromoParams(code: 'SAVE20', bagId: 'medium', specialItems: items),
      );

      expect(result, const Right<Failure, double>(20));
      verify(
        () => repository.validatePromoCode(code: 'SAVE20', bagId: 'medium', specialItems: items),
      ).called(1);
    },
  );

  test('ValidatePromoCode propagates a Failure from the repository unchanged', () async {
    const failure = UnexpectedFailure('This promo code is invalid or has expired.');
    when(
      () => repository.validatePromoCode(code: 'NOPE', bagId: null, specialItems: const []),
    ).thenAnswer((_) async => const Left(failure));

    final result = await ValidatePromoCode(repository)(const ValidatePromoParams(code: 'NOPE'));

    expect(result, const Left<Failure, double>(failure));
  });

  test('SubmitOrder delegates to CreateOrderRepository.submitOrder with every field', () async {
    final pickup = ScheduleSlot(date: DateTime(2026, 8, 1), period: SlotPeriod.morning);
    final delivery = ScheduleSlot(date: DateTime(2026, 8, 2), period: SlotPeriod.afternoon);
    const order = TrackedOrder(
      orderNumber: 'CLZ-1008',
      title: 'Cleanzy Express',
      statusLabel: 'PENDING',
      status: OrderStatus.inTransit,
      timeline: [],
    );

    when(
      () => repository.submitOrder(
        pickupAddressId: 'addr-1',
        deliveryAddressId: 'addr-2',
        serviceId: 'wash-and-iron',
        bagId: 'medium',
        specialItems: const [],
        pickup: pickup,
        delivery: delivery,
        promoCode: 'SAVE20',
      ),
    ).thenAnswer((_) async => const Right(order));

    final result = await SubmitOrder(repository)(
      SubmitOrderParams(
        pickupAddressId: 'addr-1',
        deliveryAddressId: 'addr-2',
        serviceId: 'wash-and-iron',
        bagId: 'medium',
        specialItems: const [],
        pickup: pickup,
        delivery: delivery,
        promoCode: 'SAVE20',
      ),
    );

    expect(result, const Right<Failure, TrackedOrder>(order));
  });
}
