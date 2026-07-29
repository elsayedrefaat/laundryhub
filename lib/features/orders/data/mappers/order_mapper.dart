import '../../../../core/utils/date_labels.dart';
import '../../domain/entities/order_line_item.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/order_timeline_step.dart';

/// Maps raw `orders`/`order_items`/`order_status_events` rows onto the
/// domain's [TrackedOrder] shape. Shared by `SupabaseOrdersRepository`
/// (active order + history) and `SupabaseCreateOrderRepository.submitOrder`
/// (the just-placed order), so this mapping logic exists exactly once.
abstract final class OrderMapper {
  /// The DB's 8-value lifecycle collapses onto the domain's 3-state
  /// [OrderStatus] — everything before `delivered`/`cancelled` reads as
  /// still in transit.
  static OrderStatus mapStatus(String dbStatus) => switch (dbStatus) {
    'delivered' => OrderStatus.delivered,
    'cancelled' => OrderStatus.cancelled,
    _ => OrderStatus.inTransit,
  };

  /// e.g. "picked_up" -> "PICKED UP".
  static String statusLabel(String dbStatus) => dbStatus.replaceAll('_', ' ').toUpperCase();

  /// The 4-step timeline shown for an in-transit order. [statusEvents] is
  /// `order_status_events` rows (`{'status': ..., 'created_at': ...}`) for
  /// this order — pass `const []` when unavailable (e.g. right after
  /// `create_order`, whose response doesn't include them); the timeline
  /// still renders correctly from [currentStatus] alone, just without any
  /// per-step timestamps.
  static List<OrderTimelineStep> buildTimeline({
    required String currentStatus,
    required List<Map<String, dynamic>> statusEvents,
  }) {
    final eventTimeByStatus = <String, DateTime>{
      for (final event in statusEvents)
        if (event['status'] != null && event['created_at'] != null)
          event['status'] as String: DateTime.parse(event['created_at'] as String).toLocal(),
    };

    final currentRank = _sequence.indexOf(currentStatus);
    final effectiveCurrentRank = currentRank == -1 ? 0 : currentRank;

    var currentCheckpointRank = -1;
    for (final checkpoint in _checkpoints) {
      final rank = _sequence.indexOf(checkpoint.status);
      if (rank <= effectiveCurrentRank && rank > currentCheckpointRank) {
        currentCheckpointRank = rank;
      }
    }

    return [
      for (final checkpoint in _checkpoints)
        OrderTimelineStep(
          title: checkpoint.title,
          timestampLabel: _timelineLabelFor(checkpoint.status, eventTimeByStatus),
          status: _statusFor(_sequence.indexOf(checkpoint.status), currentCheckpointRank),
        ),
    ];
  }

  /// Non-service order_items, in the "Service Details" list's shape. The
  /// `service` kind line is always $0 (its info is already folded into the
  /// bag line's label by the `create_order` RPC, e.g. "Medium Bag — Wash &
  /// Iron") — showing it separately would just be a confusing "$0" row.
  static List<OrderLineItem> buildLineItems(List<Map<String, dynamic>> orderItemRows) {
    return [
      for (final row in orderItemRows)
        if (row['kind'] != 'service')
          OrderLineItem(
            label: row['kind'] == 'special_item'
                ? '${row['label']} ×${row['quantity']}'
                : row['label'] as String,
            price: (row['line_total'] as num).toDouble(),
          ),
    ];
  }

  /// The History row's short service description, e.g. "Wash & Iron" —
  /// from the `service`-kind line this same [orderItemRows] excludes above.
  static String? serviceSummaryLabel(List<Map<String, dynamic>> orderItemRows) {
    for (final row in orderItemRows) {
      if (row['kind'] == 'service') return row['label'] as String?;
    }
    return null;
  }

  /// e.g. "Oct 05".
  static String shortDateLabel(DateTime dateTime) {
    final local = dateTime.toLocal();
    return '${DateLabels.month(local)} ${local.day.toString().padLeft(2, '0')}';
  }

  /// e.g. "Tue, Oct 05 · 7:42 PM".
  static String fullDateTimeLabel(DateTime dateTime) {
    final local = dateTime.toLocal();
    return '${DateLabels.weekday(local)}, ${shortDateLabel(local)} · ${_time12h(local)}';
  }

  static String _timelineLabelFor(String status, Map<String, DateTime> eventTimeByStatus) {
    final eventTime = eventTimeByStatus[status];
    if (eventTime != null) {
      return '${DateLabels.month(eventTime)} ${eventTime.day}, ${eventTime.year} • ${_time12h(eventTime)}';
    }
    return 'Pending';
  }

  static TimelineStepStatus _statusFor(int rank, int currentCheckpointRank) {
    if (currentCheckpointRank < 0 || rank > currentCheckpointRank) {
      return TimelineStepStatus.upcoming;
    }
    return rank == currentCheckpointRank
        ? TimelineStepStatus.current
        : TimelineStepStatus.completed;
  }

  static String _time12h(DateTime dateTime) {
    final hour24 = dateTime.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour12:$minute $period';
  }

  /// The DB's full lifecycle, in order — used only to rank checkpoints
  /// against the current status; `cancelled` is deliberately excluded since
  /// it isn't a point on this line (an order can be cancelled at any time).
  static const _sequence = [
    'pending',
    'confirmed',
    'pickup_scheduled',
    'picked_up',
    'in_progress',
    'out_for_delivery',
    'delivered',
  ];

  /// The 4 steps actually shown on the timeline. `pending` is folded into
  /// "Order Confirmed" — from the customer's point of view, placing the
  /// order already reads as confirmed.
  static const _checkpoints = [
    (status: 'pending', title: 'Order Confirmed'),
    (status: 'pickup_scheduled', title: 'Pickup Scheduled'),
    (status: 'picked_up', title: 'Picked Up'),
    (status: 'out_for_delivery', title: 'Out for Delivery'),
  ];
}
