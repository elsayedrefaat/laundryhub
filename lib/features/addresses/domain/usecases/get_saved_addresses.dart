import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/saved_address.dart';
import '../repositories/addresses_repository.dart';

class GetSavedAddresses implements UseCase<List<SavedAddress>, NoParams> {
  const GetSavedAddresses(this._repository);

  final AddressesRepository _repository;

  @override
  Future<Either<Failure, List<SavedAddress>>> call(NoParams params) => _repository.getAddresses();
}
