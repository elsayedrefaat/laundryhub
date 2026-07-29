import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/tracked_order.dart';
import '../repositories/orders_repository.dart';

class GetOrderById implements UseCase<TrackedOrder, String> {
  const GetOrderById(this._repository);

  final OrdersRepository _repository;

  @override
  Future<Either<Failure, TrackedOrder>> call(String id) => _repository.getOrderById(id);
}
