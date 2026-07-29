import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/pricing_settings.dart';
import '../repositories/create_order_repository.dart';

class GetPricingSettings implements UseCase<PricingSettings, NoParams> {
  const GetPricingSettings(this._repository);

  final CreateOrderRepository _repository;

  @override
  Future<Either<Failure, PricingSettings>> call(NoParams params) =>
      _repository.getPricingSettings();
}
