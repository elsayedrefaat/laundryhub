import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../error/failure.dart';

/// Base contract for a single-purpose business operation.
///
/// [Result] is the successful result; [Params] is the input, or [NoParams]
/// for a use case that takes no arguments.
abstract class UseCase<Result, Params> {
  Future<Either<Failure, Result>> call(Params params);
}

/// Marker type for a [UseCase] that takes no parameters.
class NoParams extends Equatable {
  const NoParams();

  @override
  List<Object?> get props => [];
}
