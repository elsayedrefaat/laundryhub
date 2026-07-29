import 'package:equatable/equatable.dart';

/// Which icon/tint treatment a notification card gets. Decoupled from any
/// backend notification "type" field (none exists — see
/// `docs/development/technical_debt.md`) so it only needs to describe
/// visual intent.
enum NotificationIconType { delivery, delivered, offer }

/// What a notification links to, e.g. tapping an "order placed" notification
/// navigates to that order. Mirrors the DB's `notification_target_type` enum.
enum NotificationTargetType { order, promo, banner, none }

/// A single row on the Notifications screen.
class AppNotification extends Equatable {
  const AppNotification({
    required this.id,
    required this.iconType,
    required this.title,
    required this.description,
    required this.timeLabel,
    this.isUnread = false,
    this.targetType = NotificationTargetType.none,
    this.targetId,
  });

  final String id;
  final NotificationIconType iconType;
  final String title;
  final String description;

  /// Pre-formatted, e.g. "2 min ago", "Yesterday", "2 days ago".
  final String timeLabel;

  final bool isUnread;

  final NotificationTargetType targetType;

  /// The id of whatever [targetType] refers to (e.g. an order's id when
  /// [targetType] is [NotificationTargetType.order]). `null` when
  /// [targetType] is [NotificationTargetType.none] or wasn't set.
  final String? targetId;

  AppNotification copyWith({bool? isUnread}) {
    return AppNotification(
      id: id,
      iconType: iconType,
      title: title,
      description: description,
      timeLabel: timeLabel,
      isUnread: isUnread ?? this.isUnread,
      targetType: targetType,
      targetId: targetId,
    );
  }

  @override
  List<Object?> get props => [
    id,
    iconType,
    title,
    description,
    timeLabel,
    isUnread,
    targetType,
    targetId,
  ];
}
