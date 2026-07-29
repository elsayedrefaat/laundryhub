import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../routing/create_order_prefill.dart';
import '../../../addresses/domain/entities/saved_address.dart';
import '../../../addresses/domain/usecases/get_default_address.dart';
import '../../../orders/domain/entities/tracked_order.dart';
import '../../domain/entities/bag_option.dart';
import '../../domain/entities/create_order_draft.dart';
import '../../domain/entities/schedule_slot.dart';
import '../../domain/entities/service_option.dart';
import '../../domain/usecases/get_bag_options.dart';
import '../../domain/usecases/get_pricing_settings.dart';
import '../../domain/usecases/get_service_options.dart';
import '../../domain/usecases/get_special_items.dart';
import '../../domain/usecases/submit_order.dart';
import '../../domain/usecases/validate_promo_code.dart';
import 'create_order_state.dart';

/// Owns the whole Create Order flow's state — provided once above all four
/// step pages (see `lib/routing/app_router.dart`), so the draft survives
/// navigation between steps.
class CreateOrderCubit extends Cubit<CreateOrderState> {
  CreateOrderCubit(
    this._getServiceOptions,
    this._getBagOptions,
    this._getSpecialItems,
    this._validatePromoCode,
    this._getPricingSettings,
    this._submitOrder,
    this._getDefaultAddress,
  ) : super(
        CreateOrderState(
          draft: CreateOrderDraft(pickup: _defaultPickupSlot(), delivery: _defaultDeliverySlot()),
        ),
      );

  final GetServiceOptions _getServiceOptions;
  final GetBagOptions _getBagOptions;
  final GetSpecialItems _getSpecialItems;
  final ValidatePromoCode _validatePromoCode;
  final GetPricingSettings _getPricingSettings;
  final SubmitOrder _submitOrder;
  final GetDefaultAddress _getDefaultAddress;

  static DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

  /// The earliest a delivery can be scheduled for a given pickup date —
  /// laundry can't be delivered before it's even been picked up, so
  /// delivery always starts the day *after* pickup, never the same day.
  static DateTime earliestDeliveryDateFor(DateTime pickupDate) =>
      _dateOnly(pickupDate).add(const Duration(days: 1));

  /// Today, morning — matches the default highlighted in [ScheduleSection]
  /// so the visually pre-selected slot is also a real, submittable value.
  static ScheduleSlot _defaultPickupSlot() =>
      ScheduleSlot(date: _dateOnly(DateTime.now()), period: SlotPeriod.morning);

  /// Tomorrow, morning — see [earliestDeliveryDateFor]; the default
  /// delivery slot must already satisfy the pickup-before-delivery rule.
  static ScheduleSlot _defaultDeliverySlot() =>
      ScheduleSlot(date: earliestDeliveryDateFor(DateTime.now()), period: SlotPeriod.morning);

  Future<void> loadServiceOptions() async {
    emit(
      state.copyWith(
        serviceOptionsStatus: CatalogStatus.loading,
        errorMessage: null,
        pricingStatus: CatalogStatus.loading,
      ),
    );
    final result = await _getServiceOptions(const NoParams());
    result.match(
      (failure) => emit(
        state.copyWith(serviceOptionsStatus: CatalogStatus.error, errorMessage: failure.message),
      ),
      (options) =>
          emit(state.copyWith(serviceOptionsStatus: CatalogStatus.loaded, serviceOptions: options)),
    );

    await _loadPricing();
  }

  /// Loads the server pricing config (shipping fee + tax rate) into the draft
  /// and tracks it with [CreateOrderState.pricingStatus] so the Review step can
  /// show a skeleton until it resolves — never a total computed from stale
  /// placeholder defaults. Exposed so the Review step can retry on error.
  Future<void> loadPricing() => _loadPricing();

  Future<void> _loadPricing() async {
    emit(state.copyWith(pricingStatus: CatalogStatus.loading));
    final pricingResult = await _getPricingSettings(const NoParams());
    pricingResult.match(
      (_) => emit(state.copyWith(pricingStatus: CatalogStatus.error)),
      (pricing) => emit(
        state.copyWith(
          pricingStatus: CatalogStatus.loaded,
          draft: state.draft.copyWith(shipping: pricing.shipping, taxRate: pricing.taxRate),
        ),
      ),
    );
  }

  void selectService(ServiceOption service) {
    emit(state.copyWith(draft: state.draft.copyWith(selectedService: service)));
  }

  Future<void> loadBagAndItems() async {
    emit(
      state.copyWith(
        bagOptionsStatus: CatalogStatus.loading,
        specialItemsStatus: CatalogStatus.loading,
        errorMessage: null,
      ),
    );

    final bagResult = await _getBagOptions(const NoParams());
    final itemsResult = await _getSpecialItems(const NoParams());

    bagResult.match(
      (failure) => emit(
        state.copyWith(bagOptionsStatus: CatalogStatus.error, errorMessage: failure.message),
      ),
      (options) =>
          emit(state.copyWith(bagOptionsStatus: CatalogStatus.loaded, bagOptions: options)),
    );
    itemsResult.match(
      (failure) => emit(
        state.copyWith(specialItemsStatus: CatalogStatus.error, errorMessage: failure.message),
      ),
      (items) => emit(
        state.copyWith(
          specialItemsStatus: CatalogStatus.loaded,
          specialItemsCatalog: items,
          draft: state.draft.copyWith(specialItems: items),
        ),
      ),
    );
  }

  void selectBag(BagOption bag) {
    emit(state.copyWith(draft: state.draft.copyWith(selectedBag: bag)));
  }

  /// Restores step 1 and 2 selections from a past order — used when a flow
  /// enters the steps directly at step 2 (Home's Quick Reorder cards),
  /// which already know the service, bag, and special items to select.
  Future<void> applyPrefill(CreateOrderPrefill prefill) async {
    await loadServiceOptions();
    final services = state.serviceOptions.where((service) => service.id == prefill.serviceId);
    if (services.isNotEmpty) selectService(services.first);

    await loadBagAndItems();
    final bags = state.bagOptions.where((bag) => bag.id == prefill.bagId);
    if (bags.isNotEmpty) selectBag(bags.first);

    prefill.specialItemQuantities.forEach(updateSpecialItemQuantity);
  }

  void updateSpecialItemQuantity(String itemId, int quantity) {
    final updated = [
      for (final item in state.draft.specialItems)
        if (item.id == itemId) item.copyWith(quantity: quantity.clamp(0, 99)) else item,
    ];
    emit(state.copyWith(draft: state.draft.copyWith(specialItems: updated)));
  }

  /// Selecting a pickup date also pushes delivery forward to the day after
  /// it whenever the currently-selected delivery date would otherwise fall
  /// on or before the new pickup date.
  void selectPickup(ScheduleSlot slot) {
    final earliestDelivery = earliestDeliveryDateFor(slot.date);
    final currentDelivery = state.draft.delivery;
    final delivery = currentDelivery == null || currentDelivery.date.isBefore(earliestDelivery)
        ? ScheduleSlot(date: earliestDelivery, period: currentDelivery?.period ?? slot.period)
        : currentDelivery;

    emit(
      state.copyWith(
        draft: state.draft.copyWith(pickup: slot, delivery: delivery),
      ),
    );
  }

  /// Clamped so a delivery date can never land on or before the current
  /// pickup date, even if called directly with an out-of-range date.
  void selectDelivery(ScheduleSlot slot) {
    final pickup = state.draft.pickup;
    final earliestDelivery = pickup == null ? slot.date : earliestDeliveryDateFor(pickup.date);
    final date = slot.date.isBefore(earliestDelivery) ? earliestDelivery : slot.date;

    emit(
      state.copyWith(
        draft: state.draft.copyWith(
          delivery: ScheduleSlot(date: date, period: slot.period),
        ),
      ),
    );
  }

  /// Resolves the signed-in user's default saved address — shown on the
  /// Review step's "Delivery Address" section (the same address
  /// [submitOrder] uses), so the section reflects reality instead of
  /// showing a placeholder when no address has been saved yet.
  Future<void> loadDefaultAddress() async {
    emit(state.copyWith(defaultAddressStatus: CatalogStatus.loading));
    final result = await _getDefaultAddress(const NoParams());
    result.match(
      (failure) => emit(
        state.copyWith(defaultAddressStatus: CatalogStatus.error, errorMessage: failure.message),
      ),
      (address) =>
          emit(state.copyWith(defaultAddressStatus: CatalogStatus.loaded, defaultAddress: address)),
    );
  }

  Future<void> applyPromoCode(String code) async {
    emit(state.copyWith(promoStatus: PromoStatus.checking, promoError: null));
    final result = await _validatePromoCode(
      ValidatePromoParams(
        code: code,
        bagId: state.draft.selectedBag?.id,
        specialItems: state.draft.specialItems,
      ),
    );
    result.match(
      (failure) =>
          emit(state.copyWith(promoStatus: PromoStatus.invalid, promoError: failure.message)),
      (discount) => emit(
        state.copyWith(
          promoStatus: PromoStatus.applied,
          // Clear any prior error now that a code applied successfully. With
          // the sentinel copyWith, an omitted `promoError` is *kept*, so it
          // must be cleared explicitly here.
          promoError: null,
          draft: state.draft.copyWith(promoCode: code, promoDiscount: discount),
        ),
      ),
    );
  }

  /// Removes an applied promo code, resetting both the validation status and
  /// the draft's discount. Relies on the sentinel [CreateOrderDraft.copyWith]
  /// to actually clear `promoCode` (passing `null`) — the previous
  /// `value ?? this.value` copyWith could not unset it.
  void removePromo() {
    emit(
      state.copyWith(
        promoStatus: PromoStatus.none,
        promoError: null,
        draft: state.draft.copyWith(promoCode: null, promoDiscount: 0),
      ),
    );
  }

  /// Places the order from the accumulated [CreateOrderDraft]. This flow
  /// has no address-picker step of its own, so the user's default saved
  /// address is used for both pickup and delivery — matching the Review
  /// step's single (currently unselectable) "Delivery Address" section.
  Future<Either<Failure, TrackedOrder>> submitOrder() async {
    final addressResult = await _getDefaultAddress(const NoParams());

    final SavedAddress? address;
    switch (addressResult) {
      case Left(value: final failure):
        return Left(failure);
      case Right(value: final value):
        address = value;
    }

    if (address == null) {
      return const Left(UnexpectedFailure('Add a saved address before placing an order.'));
    }

    final draft = state.draft;
    final selectedService = draft.selectedService;
    final selectedBag = draft.selectedBag;
    final pickup = draft.pickup;
    final delivery = draft.delivery;
    if (selectedService == null || selectedBag == null || pickup == null || delivery == null) {
      return const Left(UnexpectedFailure('Complete every step before confirming.'));
    }

    return _submitOrder(
      SubmitOrderParams(
        pickupAddressId: address.id,
        deliveryAddressId: address.id,
        serviceId: selectedService.id,
        bagId: selectedBag.id,
        specialItems: draft.specialItems,
        pickup: pickup,
        delivery: delivery,
        promoCode: draft.promoCode,
      ),
    );
  }
}
