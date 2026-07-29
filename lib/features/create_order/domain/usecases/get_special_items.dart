import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/special_item.dart';
import '../repositories/create_order_repository.dart';

class GetSpecialItems implements UseCase<List<SpecialItem>, NoParams> {
  const GetSpecialItems(this._repository);

  final CreateOrderRepository _repository;

  @override
  Future<Either<Failure, List<SpecialItem>>> call(NoParams params) => _repository.getSpecialItems();
}
