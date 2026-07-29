import 'package:equatable/equatable.dart';

/// Which service illustration represents a [QuickReorderItem].
///
/// Kept as a domain-level enum rather than an asset path so this layer
/// stays free of any presentation/asset concern — the presentation layer
/// maps each value to its `AppIcons` asset.
enum ServiceIconType { washAndIron, ironOnly, laundryMachine }

/// A past order the user can quickly repeat, shown in the Home screen's
/// "Quick Reorder" list.
class QuickReorderItem extends Equatable {
  const QuickReorderItem({
    required this.id,
    required this.iconType,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.serviceId,
    required this.bagId,
    this.specialItemQuantities = const {},
  });

  final String id;
  final ServiceIconType iconType;

  /// e.g. "Wash & Iron".
  final String title;

  /// e.g. "Medium Bag & 1x Blanket".
  final String subtitle;

  final double price;

  /// The Create Order catalog's [ServiceOption], [BagOption], and
  /// `SpecialItem` ids this past order used — kept as plain ids rather than
  /// importing those Create Order entities here, so Home stays free of a
  /// cross-feature domain dependency. Re-ordering resolves these ids
  /// against the live catalog to restore the same selections.
  final String serviceId;
  final String bagId;
  final Map<String, int> specialItemQuantities;

  @override
  List<Object?> get props => [
    id,
    iconType,
    title,
    subtitle,
    price,
    serviceId,
    bagId,
    specialItemQuantities,
  ];
}
