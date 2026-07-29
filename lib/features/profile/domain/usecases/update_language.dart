import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/profile_data.dart';
import '../repositories/profile_repository.dart';

class UpdateLanguage implements UseCase<ProfileData, String> {
  const UpdateLanguage(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, ProfileData>> call(String params) => _repository.updateLanguage(params);
}
