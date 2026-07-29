import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entities/app_notification.dart';

/// Source of the signed-in user's notifications.
abstract class NotificationsRepository {
  Future<Either<Failure, List<AppNotification>>> getNotifications();

  /// Marks notification [id] as read. Scoped to the signed-in user by the
  /// underlying datasource/RLS — a user can only ever mark their own.
  Future<Either<Failure, Unit>> markAsRead(String id);
}
