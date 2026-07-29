import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../domain/entities/app_notification.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_datasource.dart';

/// [NotificationsRepository] backed by Supabase.
///
/// Real-time delivery (Supabase Postgres-changes streaming) was considered
/// but isn't wired up — the `notifications` table isn't added to the
/// `supabase_realtime` publication, and no cubit/repository in this app
/// streams from a channel yet, so there's no existing pattern to extend.
/// See `docs/development/technical_debt.md`.
class SupabaseNotificationsRepository
    with SupabaseFailureMapper
    implements NotificationsRepository {
  SupabaseNotificationsRepository(this._datasource, this._client);

  final NotificationsDatasource _datasource;
  final SupabaseClient _client;

  @override
  Future<Either<Failure, List<AppNotification>>> getNotifications() {
    return guard(() async {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return const Left(UnexpectedFailure('You are not signed in.'));

      final rows = await _datasource.getNotifications(userId);
      return Right([for (final row in rows) _toAppNotification(row)]);
    });
  }

  @override
  Future<Either<Failure, Unit>> markAsRead(String id) {
    return guard(() async {
      final userId = _client.auth.currentUser?.id;
      if (userId == null) return const Left(UnexpectedFailure('You are not signed in.'));

      await _datasource.markAsRead(id: id, userId: userId);
      return const Right(unit);
    });
  }

  AppNotification _toAppNotification(Map<String, dynamic> row) {
    return AppNotification(
      id: row['id'] as String,
      iconType: _iconTypeFor(row['type_key'] as String?),
      title: row['title'] as String,
      description: row['description'] as String,
      timeLabel: _relativeTimeLabel(DateTime.parse(row['created_at'] as String).toLocal()),
      isUnread: row['is_read'] == false,
      targetType: _targetTypeFor(row['target_type'] as String?),
      targetId: row['target_id'] as String?,
    );
  }

  /// `type_key` is the visual-treatment column ("delivery"/"delivered"/
  /// "offer") — see `notifications` table's own column comment — so this is
  /// a direct name match, falling back to "offer" for any unrecognized key.
  NotificationIconType _iconTypeFor(String? typeKey) => switch (typeKey) {
    'delivery' => NotificationIconType.delivery,
    'delivered' => NotificationIconType.delivered,
    _ => NotificationIconType.offer,
  };

  NotificationTargetType _targetTypeFor(String? targetType) => switch (targetType) {
    'order' => NotificationTargetType.order,
    'promo' => NotificationTargetType.promo,
    'banner' => NotificationTargetType.banner,
    _ => NotificationTargetType.none,
  };

  String _relativeTimeLabel(DateTime createdAt) {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hour${diff.inHours == 1 ? '' : 's'} ago';
    if (diff.inDays == 1) return 'Yesterday';
    if (diff.inDays < 7) return '${diff.inDays} days ago';
    return '${createdAt.month.toString().padLeft(2, '0')}/${createdAt.day.toString().padLeft(2, '0')}/${createdAt.year}';
  }
}
