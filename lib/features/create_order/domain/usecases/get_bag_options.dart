import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/bag_option.dart';
import '../repositories/create_order_repository.dart';

class GetBagOptions implements UseCase<List<BagOption>, NoParams> {
  const GetBagOptions(this._repository);

  final CreateOrderRepository _repository;

  @override
  Future<Either<Failure, List<BagOption>>> call(NoParams params) => _repository.getBagOptions();
}
