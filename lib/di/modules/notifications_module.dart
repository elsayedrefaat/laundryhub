import 'package:get_it/get_it.dart';

import '../../features/notifications/data/datasources/notifications_datasource.dart';
import '../../features/notifications/data/repositories/supabase_notifications_repository.dart';
import '../../features/notifications/domain/repositories/notifications_repository.dart';
import '../../features/notifications/domain/usecases/get_notifications.dart';
import '../../features/notifications/domain/usecases/mark_notification_as_read.dart';
import '../../features/notifications/presentation/cubit/notifications_cubit.dart';

/// Notifications feature registrations.
void registerNotificationsModule(GetIt getIt) {
  getIt.registerLazySingleton<NotificationsDatasource>(
    () => SupabaseNotificationsDatasource(getIt()),
  );
  getIt.registerLazySingleton<NotificationsRepository>(
    () => SupabaseNotificationsRepository(getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => GetNotifications(getIt()));
  getIt.registerLazySingleton(() => MarkNotificationAsRead(getIt()));
  getIt.registerFactory(() => NotificationsCubit(getIt(), getIt()));
}
