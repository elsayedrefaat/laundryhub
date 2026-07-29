import 'package:equatable/equatable.dart';

import '../../../../core/utils/copy_with.dart';
import 'order_line_item.dart';
import 'order_status.dart';
import 'order_timeline_step.dart';

/// An order with a visible tracking timeline (the Orders screen's "Active"
/// tab content) or a completed/cancelled past order (the "History" tab).
class TrackedOrder extends Equatable {
  const TrackedOrder({
    required this.orderNumber,
    required this.title,
    required this.statusLabel,
    required this.status,
    required this.timeline,
    this.historyDateLabel,
    this.completedAtLabel,
    this.etaLabel,
    this.serviceSummaryLabel,
    this.items = const [],
    this.shipping = 0,
    this.tax = 0,
    this.rating,
  });

  /// e.g. "LX-9630".
  final String orderNumber;

  /// e.g. "Express Logistics".
  final String title;

  /// e.g. "IN TRANSIT" — the short label shown on the status pill.
  final String statusLabel;

  final OrderStatus status;

  final List<OrderTimelineStep> timeline;

  /// Short date shown in the History tab's list row, e.g. "Oct 05". Unset
  /// while [status] is [OrderStatus.inTransit].
  final String? historyDateLabel;

  /// Full date/time shown in the detail screen's Delivered/Cancelled
  /// banner, e.g. "Tue, Oct 05 · 7:42 PM". Unset while [status] is
  /// [OrderStatus.inTransit].
  final String? completedAtLabel;

  /// e.g. "Arriving in 15 mins" — shown only while [status] is
  /// [OrderStatus.inTransit].
  final String? etaLabel;

  /// Short service description for the History tab's list row, e.g.
  /// "Wash & Fold". Unset while [status] is [OrderStatus.inTransit].
  final String? serviceSummaryLabel;

  /// The detail screen's "Service Details" line items. Empty while
  /// [status] is [OrderStatus.inTransit] — that screen has no price
  /// breakdown, only a "Receipt" affordance (see the Order Detail page's
  /// design gap note).
  final List<OrderLineItem> items;

  final double shipping;
  final double tax;

  /// 1–5 once the customer has rated a delivered order; `null` otherwise.
  final int? rating;

  double get subtotal => items.fold(0, (sum, item) => sum + item.price);
  double get total => subtotal + shipping + tax;

  /// `rating` is sentinel-guarded so it can be cleared (omit to keep, pass
  /// `null` to clear) rather than only ever being set once.
  TrackedOrder copyWith({Object? rating = keep}) {
    return TrackedOrder(
      orderNumber: orderNumber,
      title: title,
      statusLabel: statusLabel,
      status: status,
      timeline: timeline,
      historyDateLabel: historyDateLabel,
      completedAtLabel: completedAtLabel,
      etaLabel: etaLabel,
      serviceSummaryLabel: serviceSummaryLabel,
      items: items,
      shipping: shipping,
      tax: tax,
      rating: resolve<int?>(rating, this.rating),
    );
  }

  @override
  List<Object?> get props => [
    orderNumber,
    title,
    statusLabel,
    status,
    timeline,
    historyDateLabel,
    completedAtLabel,
    etaLabel,
    serviceSummaryLabel,
    items,
    shipping,
    tax,
    rating,
  ];
}
