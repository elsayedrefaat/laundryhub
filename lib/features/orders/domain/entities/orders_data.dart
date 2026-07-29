import 'package:equatable/equatable.dart';

import 'tracked_order.dart';

/// Everything the Orders screen needs to render its loaded state.
class OrdersData extends Equatable {
  const OrdersData({required this.activeOrder, required this.historyOrders});

  /// `null` when there is no active/in-transit order — the empty state.
  final TrackedOrder? activeOrder;

  /// Past, completed or cancelled orders shown under the "History" tab.
  final List<TrackedOrder> historyOrders;

  @override
  List<Object?> get props => [activeOrder, historyOrders];
}
