import 'package:bloc_test/bloc_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/addresses/domain/entities/saved_address.dart';
import 'package:laundry_app/features/addresses/domain/usecases/get_default_address.dart';
import 'package:laundry_app/features/create_order/domain/entities/bag_option.dart';
import 'package:laundry_app/features/create_order/domain/entities/create_order_draft.dart';
import 'package:laundry_app/features/create_order/domain/entities/pricing_settings.dart';
import 'package:laundry_app/features/create_order/domain/entities/schedule_slot.dart';
import 'package:laundry_app/features/create_order/domain/entities/service_option.dart';
import 'package:laundry_app/features/create_order/domain/entities/special_item.dart';
import 'package:laundry_app/features/create_order/domain/usecases/get_bag_options.dart';
import 'package:laundry_app/features/create_order/domain/usecases/get_pricing_settings.dart';
import 'package:laundry_app/features/create_order/domain/usecases/get_service_options.dart';
import 'package:laundry_app/features/create_order/domain/usecases/get_special_items.dart';
import 'package:laundry_app/features/create_order/domain/usecases/submit_order.dart';
import 'package:laundry_app/features/create_order/domain/usecases/validate_promo_code.dart';
import 'package:laundry_app/features/create_order/presentation/cubit/create_order_cubit.dart';
import 'package:laundry_app/features/create_order/presentation/cubit/create_order_state.dart';
import 'package:laundry_app/features/orders/domain/entities/order_status.dart';
import 'package:laundry_app/features/orders/domain/entities/tracked_order.dart';
import 'package:laundry_app/routing/create_order_prefill.dart';
import 'package:mocktail/mocktail.dart';

class MockGetServiceOptions extends Mock implements GetServiceOptions {}

class MockGetBagOptions extends Mock implements GetBagOptions {}

class MockGetSpecialItems extends Mock implements GetSpecialItems {}

class MockValidatePromoCode extends Mock implements ValidatePromoCode {}

class MockGetPricingSettings extends Mock implements GetPricingSettings {}

class MockSubmitOrder extends Mock implements SubmitOrder {}

class MockGetDefaultAddress extends Mock implements GetDefaultAddress {}

void main() {
  late MockGetServiceOptions getServiceOptions;
  late MockGetBagOptions getBagOptions;
  late MockGetSpecialItems getSpecialItems;
  late MockValidatePromoCode validatePromoCode;
  late MockGetPricingSettings getPricingSettings;
  late MockSubmitOrder submitOrder;
  late MockGetDefaultAddress getDefaultAddress;

  const service = ServiceOption(
    id: 'wash-and-iron',
    iconType: ServiceIconType.washAndIron,
    title: 'Wash & Iron',
    subtitle: 'Cleaned & Pressed',
  );
  const bag = BagOption(
    id: 'medium',
    title: 'Medium Bag',
    subtitle: '10 - 15 Items Included',
    price: 25,
  );

  setUpAll(() {
    registerFallbackValue(
      SubmitOrderParams(
        pickupAddressId: '',
        deliveryAddressId: '',
        serviceId: '',
        bagId: '',
        specialItems: const [],
        pickup: ScheduleSlot(date: DateTime(2026, 1, 1), period: SlotPeriod.morning),
        delivery: ScheduleSlot(date: DateTime(2026, 1, 2), period: SlotPeriod.morning),
      ),
    );
  });

  CreateOrderCubit buildCubit() => CreateOrderCubit(
    getServiceOptions,
    getBagOptions,
    getSpecialItems,
    validatePromoCode,
    getPricingSettings,
    submitOrder,
    getDefaultAddress,
  );

  setUp(() {
    getServiceOptions = MockGetServiceOptions();
    getBagOptions = MockGetBagOptions();
    getSpecialItems = MockGetSpecialItems();
    validatePromoCode = MockValidatePromoCode();
    getPricingSettings = MockGetPricingSettings();
    submitOrder = MockSubmitOrder();
    getDefaultAddress = MockGetDefaultAddress();

    // loadServiceOptions (called directly, and via applyPrefill) also fetches
    // pricing settings — stubbed by default so tests that don't care about
    // it don't need to repeat this.
    when(
      () => getPricingSettings(const NoParams()),
    ).thenAnswer((_) async => const Right(PricingSettings(shipping: 10, taxRate: 0.08)));
  });

  test('the initial draft already has a real (non-null) pickup and delivery slot', () {
    final cubit = buildCubit();

    expect(cubit.state.draft.pickup, isNotNull);
    expect(cubit.state.draft.delivery, isNotNull);
    expect(cubit.state.draft.pickup!.period, SlotPeriod.morning);

    cubit.close();
  });

  blocTest<CreateOrderCubit, CreateOrderState>(
    'selectService updates the draft with the chosen service',
    build: buildCubit,
    act: (cubit) => cubit.selectService(service),
    verify: (cubit) => expect(cubit.state.draft.selectedService, service),
  );

  blocTest<CreateOrderCubit, CreateOrderState>(
    'selectBag updates the draft with the chosen bag',
    build: buildCubit,
    act: (cubit) => cubit.selectBag(bag),
    verify: (cubit) => expect(cubit.state.draft.selectedBag, bag),
  );

  blocTest<CreateOrderCubit, CreateOrderState>(
    'updateSpecialItemQuantity updates only the matching item and clamps to 0-99',
    build: buildCubit,
    seed: () => const CreateOrderState(
      draft: CreateOrderDraft(
        specialItems: [SpecialItem(id: 'blanket', name: 'Blanket', price: 8)],
      ),
    ),
    act: (cubit) => cubit.updateSpecialItemQuantity('blanket', 150),
    verify: (cubit) => expect(cubit.state.draft.specialItems.single.quantity, 99),
  );

  blocTest<CreateOrderCubit, CreateOrderState>(
    'selectPickup and selectDelivery both write real slots into the draft',
    build: buildCubit,
    act: (cubit) {
      final pickupDate = DateTime(2026, 7, 13);
      final deliveryDate = DateTime(2026, 7, 15);
      cubit.selectPickup(ScheduleSlot(date: pickupDate, period: SlotPeriod.afternoon));
      cubit.selectDelivery(ScheduleSlot(date: deliveryDate, period: SlotPeriod.morning));
    },
    verify: (cubit) {
      expect(cubit.state.draft.pickup!.period, SlotPeriod.afternoon);
      expect(cubit.state.draft.delivery!.date, DateTime(2026, 7, 15));
      expect(cubit.state.draft.delivery!.period, SlotPeriod.morning);
    },
  );

  group('pickup must always be before delivery', () {
    blocTest<CreateOrderCubit, CreateOrderState>(
      'selectPickup bumps an earlier delivery date forward to the next day',
      build: buildCubit,
      // Seeded directly (rather than relying on the cubit's own DateTime.now()
      // -based default) so this test's fixed dates stay valid regardless of
      // which real-world day it runs on.
      seed: () => CreateOrderState(
        draft: CreateOrderDraft(
          pickup: ScheduleSlot(date: DateTime(2026, 7, 12), period: SlotPeriod.morning),
          delivery: ScheduleSlot(date: DateTime(2026, 7, 13), period: SlotPeriod.morning),
        ),
      ),
      act: (cubit) {
        // Moving pickup to the 14th makes the seeded 13th delivery invalid
        // (same day/before).
        cubit.selectPickup(ScheduleSlot(date: DateTime(2026, 7, 14), period: SlotPeriod.morning));
      },
      verify: (cubit) {
        expect(cubit.state.draft.pickup!.date, DateTime(2026, 7, 14));
        expect(cubit.state.draft.delivery!.date, DateTime(2026, 7, 15));
      },
    );

    blocTest<CreateOrderCubit, CreateOrderState>(
      'selectPickup leaves an already-valid delivery date untouched',
      build: buildCubit,
      // Seeded directly for the same reason as the test above — a delivery
      // already valid against the *new* pickup, established without going
      // through selectDelivery (which would itself clamp against today's
      // date if pickup were still at its DateTime.now()-based default).
      seed: () => CreateOrderState(
        draft: CreateOrderDraft(
          pickup: ScheduleSlot(date: DateTime(2026, 7, 12), period: SlotPeriod.morning),
          delivery: ScheduleSlot(date: DateTime(2026, 7, 20), period: SlotPeriod.afternoon),
        ),
      ),
      act: (cubit) =>
          cubit.selectPickup(ScheduleSlot(date: DateTime(2026, 7, 14), period: SlotPeriod.morning)),
      verify: (cubit) {
        expect(cubit.state.draft.delivery!.date, DateTime(2026, 7, 20));
        expect(cubit.state.draft.delivery!.period, SlotPeriod.afternoon);
      },
    );

    blocTest<CreateOrderCubit, CreateOrderState>(
      'selectDelivery clamps a date on or before the current pickup date to the day after pickup',
      build: buildCubit,
      act: (cubit) {
        cubit.selectPickup(ScheduleSlot(date: DateTime(2026, 7, 14), period: SlotPeriod.morning));
        cubit.selectDelivery(
          ScheduleSlot(date: DateTime(2026, 7, 13), period: SlotPeriod.afternoon),
        );
      },
      verify: (cubit) => expect(cubit.state.draft.delivery!.date, DateTime(2026, 7, 15)),
    );

    test('earliestDeliveryDateFor is always exactly one day after the given pickup date', () {
      expect(
        CreateOrderCubit.earliestDeliveryDateFor(DateTime(2026, 7, 14)),
        DateTime(2026, 7, 15),
      );
    });
  });

  blocTest<CreateOrderCubit, CreateOrderState>(
    'applyPrefill resolves ids against the catalog and restores service, bag, and item quantities',
    build: buildCubit,
    setUp: () {
      when(() => getServiceOptions(const NoParams())).thenAnswer(
        (_) async => const Right([
          service,
          ServiceOption(
            id: 'iron-only',
            iconType: ServiceIconType.ironOnly,
            title: 'Iron Only',
            subtitle: 'Crisp finishing',
          ),
        ]),
      );
      when(() => getBagOptions(const NoParams())).thenAnswer(
        (_) async => const Right([
          bag,
          BagOption(id: 'small', title: 'Small Bag', subtitle: '5 - 8 Items Included', price: 20),
        ]),
      );
      when(() => getSpecialItems(const NoParams())).thenAnswer(
        (_) async => const Right([SpecialItem(id: 'blanket', name: 'Blanket', price: 8)]),
      );
    },
    act: (cubit) => cubit.applyPrefill(
      const CreateOrderPrefill(
        serviceId: 'wash-and-iron',
        bagId: 'medium',
        specialItemQuantities: {'blanket': 1},
      ),
    ),
    verify: (cubit) {
      expect(cubit.state.draft.selectedService, service);
      expect(cubit.state.draft.selectedBag, bag);
      expect(cubit.state.draft.specialItems.single.quantity, 1);
    },
  );

  blocTest<CreateOrderCubit, CreateOrderState>(
    'applyPromoCode emits [checking, applied] and records the discount on success',
    build: buildCubit,
    setUp: () => when(
      () => validatePromoCode(const ValidatePromoParams(code: 'SAVE20')),
    ).thenAnswer((_) async => const Right(20)),
    act: (cubit) => cubit.applyPromoCode('SAVE20'),
    expect: () => [
      predicate<CreateOrderState>((s) => s.promoStatus == PromoStatus.checking),
      predicate<CreateOrderState>(
        (s) =>
            s.promoStatus == PromoStatus.applied &&
            s.draft.promoCode == 'SAVE20' &&
            s.draft.promoDiscount == 20,
      ),
    ],
  );

  blocTest<CreateOrderCubit, CreateOrderState>(
    'applyPromoCode emits [checking, invalid] with an error message on failure',
    build: buildCubit,
    setUp: () => when(() => validatePromoCode(const ValidatePromoParams(code: 'NOPE'))).thenAnswer(
      (_) async => const Left(UnexpectedFailure('This promo code is invalid or has expired.')),
    ),
    act: (cubit) => cubit.applyPromoCode('NOPE'),
    expect: () => [
      predicate<CreateOrderState>((s) => s.promoStatus == PromoStatus.checking),
      predicate<CreateOrderState>(
        (s) =>
            s.promoStatus == PromoStatus.invalid &&
            s.promoError == 'This promo code is invalid or has expired.',
      ),
    ],
  );

  blocTest<CreateOrderCubit, CreateOrderState>(
    'loadServiceOptions applies the fetched pricing settings to the draft estimate',
    build: buildCubit,
    setUp: () {
      when(
        () => getServiceOptions(const NoParams()),
      ).thenAnswer((_) async => const Right([service]));
      when(
        () => getPricingSettings(const NoParams()),
      ).thenAnswer((_) async => const Right(PricingSettings(shipping: 30, taxRate: 0.14)));
    },
    act: (cubit) => cubit.loadServiceOptions(),
    verify: (cubit) {
      expect(cubit.state.draft.shipping, 30);
      expect(cubit.state.draft.taxRate, 0.14);
    },
  );

  test(
    'submitOrder sources the address from GetDefaultAddress and delegates to SubmitOrder with the draft',
    () async {
      final cubit = buildCubit();
      final pickup = ScheduleSlot(date: DateTime(2026, 8, 1), period: SlotPeriod.morning);
      final delivery = ScheduleSlot(date: DateTime(2026, 8, 2), period: SlotPeriod.afternoon);
      cubit.selectService(service);
      cubit.selectBag(bag);
      cubit.selectPickup(pickup);
      cubit.selectDelivery(delivery);

      const address = SavedAddress(
        id: 'addr-1',
        label: 'Home',
        streetAddress: '165 Almaza',
        city: 'Cairo',
      );
      const order = TrackedOrder(
        orderNumber: 'CLZ-1008',
        title: 'Cleanzy Express',
        statusLabel: 'PENDING',
        status: OrderStatus.inTransit,
        timeline: [],
      );
      when(() => getDefaultAddress(const NoParams())).thenAnswer((_) async => const Right(address));
      when(
        () => submitOrder(
          SubmitOrderParams(
            pickupAddressId: 'addr-1',
            deliveryAddressId: 'addr-1',
            serviceId: 'wash-and-iron',
            bagId: 'medium',
            specialItems: const [],
            pickup: pickup,
            delivery: delivery,
          ),
        ),
      ).thenAnswer((_) async => const Right(order));

      final result = await cubit.submitOrder();

      expect(result, const Right<Failure, TrackedOrder>(order));
      await cubit.close();
    },
  );

  test(
    'submitOrder returns a failure without calling SubmitOrder when there is no saved address',
    () async {
      final cubit = buildCubit();
      when(() => getDefaultAddress(const NoParams())).thenAnswer((_) async => const Right(null));

      final result = await cubit.submitOrder();

      expect(
        result,
        const Left<Failure, TrackedOrder>(
          UnexpectedFailure('Add a saved address before placing an order.'),
        ),
      );
      verifyNever(() => submitOrder(any()));
      await cubit.close();
    },
  );

  test(
    'submitOrder returns a failure without calling SubmitOrder when service/bag/schedule are incomplete',
    () async {
      // A freshly-constructed cubit has no selected service or bag (only the
      // draft's built-in default pickup/delivery slots) — this is the exact
      // shape a cubit would have if the Review step were ever reached
      // without completing steps 1-2 first (e.g. a direct/deep-linked
      // navigation into the Create Order shell at its last route). Guards
      // the fix for the force-unwrap crash this used to cause.
      final cubit = buildCubit();
      const address = SavedAddress(
        id: 'addr-1',
        label: 'Home',
        streetAddress: '165 Almaza',
        city: 'Cairo',
      );
      when(() => getDefaultAddress(const NoParams())).thenAnswer((_) async => const Right(address));

      final result = await cubit.submitOrder();

      expect(
        result,
        const Left<Failure, TrackedOrder>(
          UnexpectedFailure('Complete every step before confirming.'),
        ),
      );
      verifyNever(() => submitOrder(any()));
      await cubit.close();
    },
  );
}
