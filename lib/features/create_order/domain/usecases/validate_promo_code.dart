import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/special_item.dart';
import '../repositories/create_order_repository.dart';

class ValidatePromoParams extends Equatable {
  const ValidatePromoParams({required this.code, this.bagId, this.specialItems = const []});

  final String code;

  /// The currently selected bag and special items, so a percentage-based
  /// promo is validated against the real cart subtotal — omitting these
  /// would silently price a percent-off code against a zero subtotal.
  final String? bagId;
  final List<SpecialItem> specialItems;

  @override
  List<Object?> get props => [code, bagId, specialItems];
}

class ValidatePromoCode implements UseCase<double, ValidatePromoParams> {
  const ValidatePromoCode(this._repository);

  final CreateOrderRepository _repository;

  @override
  Future<Either<Failure, double>> call(ValidatePromoParams params) {
    return _repository.validatePromoCode(
      code: params.code,
      bagId: params.bagId,
      specialItems: params.specialItems,
    );
  }
}
