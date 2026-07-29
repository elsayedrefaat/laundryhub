import 'package:equatable/equatable.dart';

/// Lifecycle status of an [ActiveOrder].
enum OrderStatus {
  inProgress;

  /// Label shown on the status badge, e.g. "IN PROGRESS".
  String get label => switch (this) {
    OrderStatus.inProgress => 'IN PROGRESS',
  };
}

/// The user's currently in-flight order, shown on the Home screen.
///
/// A `null` [ActiveOrder] (see `HomeData.activeOrder`) represents the empty
/// state — no order in progress.
class ActiveOrder extends Equatable {
  const ActiveOrder({
    required this.orderNumber,
    required this.pickupTimeLabel,
    required this.status,
    required this.progress,
  });

  /// e.g. "LX-9630".
  final String orderNumber;

  /// Pre-formatted pickup time, e.g. "Pickup Today 6:00 PM".
  final String pickupTimeLabel;

  final OrderStatus status;

  /// Overall completion, `0.0`–`1.0`.
  final double progress;

  @override
  List<Object?> get props => [orderNumber, pickupTimeLabel, status, progress];
}
