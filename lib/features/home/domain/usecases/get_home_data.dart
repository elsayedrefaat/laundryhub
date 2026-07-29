import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/home_data.dart';
import '../repositories/home_repository.dart';

/// Fetches the data needed to render the Home screen.
class GetHomeData implements UseCase<HomeData, NoParams> {
  const GetHomeData(this._repository);

  final HomeRepository _repository;

  @override
  Future<Either<Failure, HomeData>> call(NoParams params) => _repository.getHomeData();
}
