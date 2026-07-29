import 'package:equatable/equatable.dart';

import '../../../../core/utils/copy_with.dart';
import 'bag_option.dart';
import 'schedule_slot.dart';
import 'service_option.dart';
import 'special_item.dart';

/// The user's accumulated selections across the Create Order flow.
class CreateOrderDraft extends Equatable {
  const CreateOrderDraft({
    this.selectedService,
    this.selectedBag,
    this.specialItems = const [],
    this.pickup,
    this.delivery,
    this.promoCode,
    this.promoDiscount = 0,
    this.shipping = 10,
    this.taxRate = 0.08,
  });

  final ServiceOption? selectedService;
  final BagOption? selectedBag;
  final List<SpecialItem> specialItems;
  final ScheduleSlot? pickup;
  final ScheduleSlot? delivery;

  /// The applied promo code, once successfully validated.
  final String? promoCode;

  /// Flat discount amount from [promoCode], `0` if none applied.
  final double promoDiscount;

  /// The estimate shown on the Review step — defaults match the original
  /// hardcoded values, overridden with the real `app_settings` once
  /// [CreateOrderCubit.loadServiceOptions] fetches them. Purely a client
  /// estimate: `create_order`'s RPC recomputes both authoritatively and
  /// ignores whatever the client sends.
  final double shipping;
  final double taxRate;

  double get specialItemsTotal =>
      specialItems.fold(0, (sum, item) => sum + item.price * item.quantity);

  double get subtotal => (selectedBag?.price ?? 0) + specialItemsTotal;

  double get tax => (subtotal + shipping) * taxRate;

  double get total => subtotal + shipping + tax - promoDiscount;

  /// Nullable fields (`selectedService`, `selectedBag`, `pickup`, `delivery`,
  /// `promoCode`) are sentinel-guarded so they can be intentionally cleared:
  /// omit the argument to keep the current value, or pass `null` to clear it.
  /// This is what makes [CreateOrderCubit.removePromo] possible — previously a
  /// `value ?? this.value` copyWith could never unset an applied promo.
  CreateOrderDraft copyWith({
    Object? selectedService = keep,
    Object? selectedBag = keep,
    List<SpecialItem>? specialItems,
    Object? pickup = keep,
    Object? delivery = keep,
    Object? promoCode = keep,
    double? promoDiscount,
    double? shipping,
    double? taxRate,
  }) {
    return CreateOrderDraft(
      selectedService: resolve<ServiceOption?>(selectedService, this.selectedService),
      selectedBag: resolve<BagOption?>(selectedBag, this.selectedBag),
      specialItems: specialItems ?? this.specialItems,
      pickup: resolve<ScheduleSlot?>(pickup, this.pickup),
      delivery: resolve<ScheduleSlot?>(delivery, this.delivery),
      promoCode: resolve<String?>(promoCode, this.promoCode),
      promoDiscount: promoDiscount ?? this.promoDiscount,
      shipping: shipping ?? this.shipping,
      taxRate: taxRate ?? this.taxRate,
    );
  }

  @override
  List<Object?> get props => [
    selectedService,
    selectedBag,
    specialItems,
    pickup,
    delivery,
    promoCode,
    promoDiscount,
    shipping,
    taxRate,
  ];
}
