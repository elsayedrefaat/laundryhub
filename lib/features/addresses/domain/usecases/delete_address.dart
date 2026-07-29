import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/saved_address.dart';
import '../repositories/addresses_repository.dart';

class DeleteAddress implements UseCase<List<SavedAddress>, String> {
  const DeleteAddress(this._repository);

  final AddressesRepository _repository;

  @override
  Future<Either<Failure, List<SavedAddress>>> call(String id) => _repository.deleteAddress(id);
}
