import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_notifications.dart';
import '../../domain/usecases/mark_notification_as_read.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  NotificationsCubit(this._getNotifications, this._markNotificationAsRead)
    : super(const NotificationsInitial());

  final GetNotifications _getNotifications;
  final MarkNotificationAsRead _markNotificationAsRead;

  Future<void> load() async {
    emit(const NotificationsLoading());
    final result = await _getNotifications(const NoParams());
    result.match(
      (failure) => emit(NotificationsError(failure.message)),
      (notifications) => emit(NotificationsLoaded(notifications)),
    );
  }

  /// Marks [id] as read on the backend, then reflects that in the currently
  /// loaded list — only on confirmed success, so the UI never shows a "read"
  /// state the backend hasn't actually recorded.
  Future<void> markAsRead(String id) async {
    final state = this.state;
    if (state is! NotificationsLoaded) return;

    final result = await _markNotificationAsRead(id);
    result.match((_) {}, (_) {
      emit(
        NotificationsLoaded([
          for (final notification in state.notifications)
            if (notification.id == id) notification.copyWith(isUnread: false) else notification,
        ]),
      );
    });
  }
}
