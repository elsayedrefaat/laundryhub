import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/tracked_order.dart';
import '../repositories/orders_repository.dart';

class SubmitOrderRatingParams extends Equatable {
  const SubmitOrderRatingParams({required this.orderNumber, required this.rating});

  final String orderNumber;

  /// 1–5.
  final int rating;

  @override
  List<Object?> get props => [orderNumber, rating];
}

class SubmitOrderRating implements UseCase<TrackedOrder, SubmitOrderRatingParams> {
  const SubmitOrderRating(this._repository);

  final OrdersRepository _repository;

  @override
  Future<Either<Failure, TrackedOrder>> call(SubmitOrderRatingParams params) {
    return _repository.submitRating(orderNumber: params.orderNumber, rating: params.rating);
  }
}
