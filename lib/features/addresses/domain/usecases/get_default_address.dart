import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/saved_address.dart';
import '../repositories/addresses_repository.dart';

class GetDefaultAddress implements UseCase<SavedAddress?, NoParams> {
  const GetDefaultAddress(this._repository);

  final AddressesRepository _repository;

  @override
  Future<Either<Failure, SavedAddress?>> call(NoParams params) => _repository.getDefaultAddress();
}
