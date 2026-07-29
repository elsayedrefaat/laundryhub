import 'package:bloc_test/bloc_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/notifications/domain/entities/app_notification.dart';
import 'package:laundry_app/features/notifications/domain/usecases/get_notifications.dart';
import 'package:laundry_app/features/notifications/domain/usecases/mark_notification_as_read.dart';
import 'package:laundry_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:laundry_app/features/notifications/presentation/cubit/notifications_state.dart';
import 'package:mocktail/mocktail.dart';

class MockGetNotifications extends Mock implements GetNotifications {}

class MockMarkNotificationAsRead extends Mock implements MarkNotificationAsRead {}

void main() {
  late MockGetNotifications getNotifications;
  late MockMarkNotificationAsRead markNotificationAsRead;

  const notifications = <AppNotification>[
    AppNotification(
      id: 'n1',
      iconType: NotificationIconType.delivery,
      title: 'Your laundry is on the way',
      description: 'Order #1042 is out for delivery',
      timeLabel: '2 min ago',
      isUnread: true,
    ),
  ];

  setUp(() {
    getNotifications = MockGetNotifications();
    markNotificationAsRead = MockMarkNotificationAsRead();
  });

  NotificationsCubit buildCubit() => NotificationsCubit(getNotifications, markNotificationAsRead);

  blocTest<NotificationsCubit, NotificationsState>(
    'emits [Loading, Loaded] when the use case succeeds',
    setUp: () => when(
      () => getNotifications(const NoParams()),
    ).thenAnswer((_) async => const Right(notifications)),
    build: buildCubit,
    act: (cubit) => cubit.load(),
    expect: () => [const NotificationsLoading(), const NotificationsLoaded(notifications)],
  );

  blocTest<NotificationsCubit, NotificationsState>(
    'emits [Loading, Error] when the use case fails',
    setUp: () => when(
      () => getNotifications(const NoParams()),
    ).thenAnswer((_) async => const Left(UnexpectedFailure('offline'))),
    build: buildCubit,
    act: (cubit) => cubit.load(),
    expect: () => [const NotificationsLoading(), const NotificationsError('offline')],
  );

  blocTest<NotificationsCubit, NotificationsState>(
    'markAsRead flips the matching notification to read on success',
    setUp: () {
      when(
        () => getNotifications(const NoParams()),
      ).thenAnswer((_) async => const Right(notifications));
      when(() => markNotificationAsRead('n1')).thenAnswer((_) async => const Right(unit));
    },
    build: buildCubit,
    act: (cubit) async {
      await cubit.load();
      await cubit.markAsRead('n1');
    },
    expect: () => [
      const NotificationsLoading(),
      const NotificationsLoaded(notifications),
      NotificationsLoaded([notifications.first.copyWith(isUnread: false)]),
    ],
  );

  blocTest<NotificationsCubit, NotificationsState>(
    'markAsRead leaves the list unchanged when the use case fails',
    setUp: () {
      when(
        () => getNotifications(const NoParams()),
      ).thenAnswer((_) async => const Right(notifications));
      when(
        () => markNotificationAsRead('n1'),
      ).thenAnswer((_) async => const Left(UnexpectedFailure('offline')));
    },
    build: buildCubit,
    act: (cubit) async {
      await cubit.load();
      await cubit.markAsRead('n1');
    },
    expect: () => [const NotificationsLoading(), const NotificationsLoaded(notifications)],
  );
}
