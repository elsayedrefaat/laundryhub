import 'package:equatable/equatable.dart';

import 'active_order.dart';
import 'home_banner.dart';
import 'pickup_location.dart';
import 'quick_reorder_item.dart';

/// Everything the Home screen needs to render its loaded state.
class HomeData extends Equatable {
  const HomeData({
    required this.userName,
    required this.pickupLocation,
    required this.activeOrder,
    required this.quickReorderItems,
    this.banner,
  });

  /// Shown in the "Welcome back, {userName}" greeting.
  final String userName;

  final PickupLocation pickupLocation;

  /// `null` when the user has no order in progress — the empty state.
  final ActiveOrder? activeOrder;

  /// Empty when the user has no reorder history — the empty state.
  final List<QuickReorderItem> quickReorderItems;

  /// `null` when there's no currently-active promotional banner — the
  /// Home screen hides the banner section entirely in that case.
  final HomeBanner? banner;

  HomeData copyWith({PickupLocation? pickupLocation}) {
    return HomeData(
      userName: userName,
      pickupLocation: pickupLocation ?? this.pickupLocation,
      activeOrder: activeOrder,
      quickReorderItems: quickReorderItems,
      banner: banner,
    );
  }

  @override
  List<Object?> get props => [userName, pickupLocation, activeOrder, quickReorderItems, banner];
}
