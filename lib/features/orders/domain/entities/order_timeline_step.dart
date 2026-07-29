import 'package:equatable/equatable.dart';

/// Where a single [OrderTimelineStep] stands relative to "now".
enum TimelineStepStatus { completed, current, upcoming }

/// One row in a [TrackedOrder]'s vertical timeline.
class OrderTimelineStep extends Equatable {
  const OrderTimelineStep({
    required this.title,
    required this.timestampLabel,
    required this.status,
  });

  final String title;

  /// Pre-formatted, e.g. "Oct 24, 2023 • 09:15 AM" or "Estimated: Oct 26, 2023".
  final String timestampLabel;

  final TimelineStepStatus status;

  @override
  List<Object?> get props => [title, timestampLabel, status];
}
