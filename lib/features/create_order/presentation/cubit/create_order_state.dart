import 'package:equatable/equatable.dart';

import '../../../../core/utils/copy_with.dart';
import '../../../addresses/domain/entities/saved_address.dart';
import '../../domain/entities/bag_option.dart';
import '../../domain/entities/create_order_draft.dart';
import '../../domain/entities/service_option.dart';
import '../../domain/entities/special_item.dart';

enum CatalogStatus { initial, loading, loaded, error }

enum PromoStatus { none, checking, applied, invalid }

/// State for the whole Create Order flow: catalog-loading status for each
/// step's reference data, promo-code validation status, plus the [draft]
/// accumulated so far.
class CreateOrderState extends Equatable {
  const CreateOrderState({
    this.serviceOptionsStatus = CatalogStatus.initial,
    this.serviceOptions = const [],
    this.bagOptionsStatus = CatalogStatus.initial,
    this.bagOptions = const [],
    this.specialItemsStatus = CatalogStatus.initial,
    this.specialItemsCatalog = const [],
    this.errorMessage,
    this.promoStatus = PromoStatus.none,
    this.promoError,
    this.draft = const CreateOrderDraft(),
    this.defaultAddressStatus = CatalogStatus.initial,
    this.defaultAddress,
    this.pricingStatus = CatalogStatus.initial,
  });

  final CatalogStatus serviceOptionsStatus;
  final List<ServiceOption> serviceOptions;

  final CatalogStatus bagOptionsStatus;
  final List<BagOption> bagOptions;

  final CatalogStatus specialItemsStatus;
  final List<SpecialItem> specialItemsCatalog;

  final String? errorMessage;

  final PromoStatus promoStatus;
  final String? promoError;

  final CreateOrderDraft draft;

  /// Status of resolving the signed-in user's default saved address — shown
  /// on the Review step's "Delivery Address" section, which
  /// `CreateOrderCubit.submitOrder` also sources its address from.
  final CatalogStatus defaultAddressStatus;

  /// `null` once [defaultAddressStatus] is `loaded` and the user has no
  /// saved address yet — the Review step prompts them to add one rather
  /// than showing a fabricated address.
  final SavedAddress? defaultAddress;

  /// Status of loading server pricing (`shipping_fee`, `tax_rate`) from
  /// `app_settings`. The Review step must NOT render shipping/tax/total from
  /// the draft's placeholder defaults until this is [CatalogStatus.loaded];
  /// otherwise it would briefly show a total that disagrees with the
  /// server-authoritative one. Until then it shows a skeleton.
  final CatalogStatus pricingStatus;

  /// Nullable fields (`errorMessage`, `promoError`, `defaultAddress`) are
  /// sentinel-guarded so they can be cleared: omit to keep, pass `null` to
  /// clear. This fixes two latent issues at once — `errorMessage` could never
  /// be cleared once set (`?? this`), and `promoError` was cleared on *every*
  /// unrelated `copyWith` (passed directly), so refreshing the draft silently
  /// wiped a promo error message.
  CreateOrderState copyWith({
    CatalogStatus? serviceOptionsStatus,
    List<ServiceOption>? serviceOptions,
    CatalogStatus? bagOptionsStatus,
    List<BagOption>? bagOptions,
    CatalogStatus? specialItemsStatus,
    List<SpecialItem>? specialItemsCatalog,
    Object? errorMessage = keep,
    PromoStatus? promoStatus,
    Object? promoError = keep,
    CreateOrderDraft? draft,
    CatalogStatus? defaultAddressStatus,
    Object? defaultAddress = keep,
    CatalogStatus? pricingStatus,
  }) {
    return CreateOrderState(
      serviceOptionsStatus: serviceOptionsStatus ?? this.serviceOptionsStatus,
      serviceOptions: serviceOptions ?? this.serviceOptions,
      bagOptionsStatus: bagOptionsStatus ?? this.bagOptionsStatus,
      bagOptions: bagOptions ?? this.bagOptions,
      specialItemsStatus: specialItemsStatus ?? this.specialItemsStatus,
      specialItemsCatalog: specialItemsCatalog ?? this.specialItemsCatalog,
      errorMessage: resolve<String?>(errorMessage, this.errorMessage),
      promoStatus: promoStatus ?? this.promoStatus,
      promoError: resolve<String?>(promoError, this.promoError),
      draft: draft ?? this.draft,
      defaultAddressStatus: defaultAddressStatus ?? this.defaultAddressStatus,
      defaultAddress: resolve<SavedAddress?>(defaultAddress, this.defaultAddress),
      pricingStatus: pricingStatus ?? this.pricingStatus,
    );
  }

  @override
  List<Object?> get props => [
    serviceOptionsStatus,
    serviceOptions,
    bagOptionsStatus,
    bagOptions,
    specialItemsStatus,
    specialItemsCatalog,
    errorMessage,
    promoStatus,
    promoError,
    draft,
    defaultAddressStatus,
    defaultAddress,
    pricingStatus,
  ];
}
