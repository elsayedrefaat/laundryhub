import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/notifications/domain/entities/app_notification.dart';
import 'package:laundry_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:laundry_app/features/notifications/domain/usecases/get_notifications.dart';
import 'package:mocktail/mocktail.dart';

class MockNotificationsRepository extends Mock implements NotificationsRepository {}

void main() {
  late MockNotificationsRepository repository;
  late GetNotifications useCase;

  setUp(() {
    repository = MockNotificationsRepository();
    useCase = GetNotifications(repository);
  });

  const notifications = <AppNotification>[];

  test('delegates to NotificationsRepository.getNotifications and returns its result', () async {
    when(() => repository.getNotifications()).thenAnswer((_) async => const Right(notifications));

    final result = await useCase(const NoParams());

    expect(result, const Right<Failure, List<AppNotification>>(notifications));
    verify(() => repository.getNotifications()).called(1);
  });

  test('propagates a Failure from the repository unchanged', () async {
    const failure = UnexpectedFailure();
    when(() => repository.getNotifications()).thenAnswer((_) async => const Left(failure));

    final result = await useCase(const NoParams());

    expect(result, const Left<Failure, List<AppNotification>>(failure));
  });
}
