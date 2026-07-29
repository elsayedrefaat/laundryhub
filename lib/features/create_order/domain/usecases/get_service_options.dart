import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/service_option.dart';
import '../repositories/create_order_repository.dart';

class GetServiceOptions implements UseCase<List<ServiceOption>, NoParams> {
  const GetServiceOptions(this._repository);

  final CreateOrderRepository _repository;

  @override
  Future<Either<Failure, List<ServiceOption>>> call(NoParams params) =>
      _repository.getServiceOptions();
}
