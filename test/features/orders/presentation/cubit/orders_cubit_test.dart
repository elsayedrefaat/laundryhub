import 'package:bloc_test/bloc_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/orders/domain/entities/order_status.dart';
import 'package:laundry_app/features/orders/domain/entities/orders_data.dart';
import 'package:laundry_app/features/orders/domain/entities/tracked_order.dart';
import 'package:laundry_app/features/orders/domain/usecases/get_order_by_id.dart';
import 'package:laundry_app/features/orders/domain/usecases/get_orders.dart';
import 'package:laundry_app/features/orders/domain/usecases/submit_order_rating.dart';
import 'package:laundry_app/features/orders/presentation/cubit/orders_cubit.dart';
import 'package:laundry_app/features/orders/presentation/cubit/orders_state.dart';
import 'package:mocktail/mocktail.dart';

class MockGetOrders extends Mock implements GetOrders {}

class MockSubmitOrderRating extends Mock implements SubmitOrderRating {}

class MockGetOrderById extends Mock implements GetOrderById {}

void main() {
  late MockGetOrders getOrders;
  late MockSubmitOrderRating submitOrderRating;
  late MockGetOrderById getOrderById;

  const ordersData = OrdersData(activeOrder: null, historyOrders: []);
  const order = TrackedOrder(
    orderNumber: '1038',
    title: 'Express Logistics',
    statusLabel: 'DELIVERED',
    status: OrderStatus.delivered,
    timeline: [],
  );

  setUpAll(() {
    registerFallbackValue(const SubmitOrderRatingParams(orderNumber: '', rating: 0));
  });

  setUp(() {
    getOrders = MockGetOrders();
    submitOrderRating = MockSubmitOrderRating();
    getOrderById = MockGetOrderById();
  });

  OrdersCubit buildCubit() => OrdersCubit(getOrders, submitOrderRating, getOrderById);

  blocTest<OrdersCubit, OrdersState>(
    'emits [Loading, Loaded] when the use case succeeds',
    setUp: () =>
        when(() => getOrders(const NoParams())).thenAnswer((_) async => const Right(ordersData)),
    build: buildCubit,
    act: (cubit) => cubit.load(),
    expect: () => [const OrdersLoading(), const OrdersLoaded(ordersData)],
  );

  blocTest<OrdersCubit, OrdersState>(
    'emits [Loading, Error] when the use case fails',
    setUp: () => when(
      () => getOrders(const NoParams()),
    ).thenAnswer((_) async => const Left(UnexpectedFailure('offline'))),
    build: buildCubit,
    act: (cubit) => cubit.load(),
    expect: () => [const OrdersLoading(), const OrdersError('offline')],
  );

  test('submitRating returns the updated order on success', () async {
    when(() => submitOrderRating(any())).thenAnswer((_) async => const Right(order));
    final cubit = buildCubit();

    final result = await cubit.submitRating(orderNumber: '1038', rating: 5);

    expect(result, order);
  });

  test('submitRating returns null on failure', () async {
    when(
      () => submitOrderRating(any()),
    ).thenAnswer((_) async => const Left(UnexpectedFailure('offline')));
    final cubit = buildCubit();

    final result = await cubit.submitRating(orderNumber: '1038', rating: 5);

    expect(result, isNull);
  });

  test('getOrderById returns the order on success', () async {
    when(() => getOrderById('order-1')).thenAnswer((_) async => const Right(order));
    final cubit = buildCubit();

    final result = await cubit.getOrderById('order-1');

    expect(result, order);
  });

  test('getOrderById returns null on failure', () async {
    when(
      () => getOrderById('order-1'),
    ).thenAnswer((_) async => const Left(UnexpectedFailure('not found')));
    final cubit = buildCubit();

    final result = await cubit.getOrderById('order-1');

    expect(result, isNull);
  });
}
