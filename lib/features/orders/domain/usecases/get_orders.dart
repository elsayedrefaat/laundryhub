import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/orders_data.dart';
import '../repositories/orders_repository.dart';

/// Fetches the data needed to render the Orders screen.
class GetOrders implements UseCase<OrdersData, NoParams> {
  const GetOrders(this._repository);

  final OrdersRepository _repository;

  @override
  Future<Either<Failure, OrdersData>> call(NoParams params) => _repository.getOrders();
}
