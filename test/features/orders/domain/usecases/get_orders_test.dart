import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/orders/domain/entities/orders_data.dart';
import 'package:laundry_app/features/orders/domain/repositories/orders_repository.dart';
import 'package:laundry_app/features/orders/domain/usecases/get_orders.dart';
import 'package:mocktail/mocktail.dart';

class MockOrdersRepository extends Mock implements OrdersRepository {}

void main() {
  late MockOrdersRepository repository;
  late GetOrders useCase;

  setUp(() {
    repository = MockOrdersRepository();
    useCase = GetOrders(repository);
  });

  const ordersData = OrdersData(activeOrder: null, historyOrders: []);

  test('delegates to OrdersRepository.getOrders and returns its result', () async {
    when(() => repository.getOrders()).thenAnswer((_) async => const Right(ordersData));

    final result = await useCase(const NoParams());

    expect(result, const Right<Failure, OrdersData>(ordersData));
    verify(() => repository.getOrders()).called(1);
  });

  test('propagates a Failure from the repository unchanged', () async {
    const failure = UnexpectedFailure();
    when(() => repository.getOrders()).thenAnswer((_) async => const Left(failure));

    final result = await useCase(const NoParams());

    expect(result, const Left<Failure, OrdersData>(failure));
  });
}
