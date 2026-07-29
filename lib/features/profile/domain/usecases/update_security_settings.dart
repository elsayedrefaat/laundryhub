import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/profile_data.dart';
import '../repositories/profile_repository.dart';

class UpdateSecuritySettingsParams extends Equatable {
  const UpdateSecuritySettingsParams({required this.faceIdEnabled, required this.twoFactorEnabled});

  final bool faceIdEnabled;
  final bool twoFactorEnabled;

  @override
  List<Object?> get props => [faceIdEnabled, twoFactorEnabled];
}

class UpdateSecuritySettings implements UseCase<ProfileData, UpdateSecuritySettingsParams> {
  const UpdateSecuritySettings(this._repository);

  final ProfileRepository _repository;

  @override
  Future<Either<Failure, ProfileData>> call(UpdateSecuritySettingsParams params) {
    return _repository.updateSecuritySettings(
      faceIdEnabled: params.faceIdEnabled,
      twoFactorEnabled: params.twoFactorEnabled,
    );
  }
}
