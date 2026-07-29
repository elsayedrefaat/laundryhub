import 'package:fpdart/fpdart.dart';

import '../../../../core/error/failure.dart';
import '../entities/profile_data.dart';

/// Source of the signed-in user's profile data.
abstract class ProfileRepository {
  Future<Either<Failure, ProfileData>> getProfile();

  /// Updates the editable fields (name, email) and returns the full,
  /// updated profile. Phone number is verified and not editable here — see
  /// [ProfileData.phoneNumber].
  Future<Either<Failure, ProfileData>> updateProfile({required String name, required String email});

  Future<Either<Failure, ProfileData>> updateLanguage(String language);

  Future<Either<Failure, ProfileData>> updateSecuritySettings({
    required bool faceIdEnabled,
    required bool twoFactorEnabled,
  });
}
