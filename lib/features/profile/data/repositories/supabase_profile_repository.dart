import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/error/failure_mapper.dart';
import '../../domain/entities/profile_data.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_datasource.dart';

/// Supabase-backed [ProfileRepository] — the active registration (see
/// `injection_container.dart`). The use cases, cubit, and widgets all depend
/// only on the abstract [ProfileRepository], so this replaced the in-memory
/// implementation with no changes needed anywhere else.
class SupabaseProfileRepository with SupabaseFailureMapper implements ProfileRepository {
  SupabaseProfileRepository(this._datasource, this._client);

  final ProfileDatasource _datasource;
  final SupabaseClient _client;

  String? get _uid => _client.auth.currentUser?.id;

  @override
  Future<Either<Failure, ProfileData>> getProfile() async {
    return guard(() async {
      final model = await _datasource.getCurrentProfile();
      if (model == null) {
        return const Left(UnexpectedFailure('Your profile could not be found.'));
      }
      return Right(model.toProfileData());
    });
  }

  @override
  Future<Either<Failure, ProfileData>> updateProfile({
    required String name,
    required String email,
  }) async {
    return guard(() async {
      final uid = _uid;
      if (uid == null) return const Left(UnexpectedFailure('You are not signed in.'));
      final model = await _datasource.updateProfile(userId: uid, name: name, email: email);
      return Right(model.toProfileData());
    });
  }

  @override
  Future<Either<Failure, ProfileData>> updateLanguage(String language) async {
    return guard(() async {
      final uid = _uid;
      if (uid == null) return const Left(UnexpectedFailure('You are not signed in.'));
      final model = await _datasource.updateLanguage(userId: uid, language: language);
      return Right(model.toProfileData());
    });
  }

  @override
  Future<Either<Failure, ProfileData>> updateSecuritySettings({
    required bool faceIdEnabled,
    required bool twoFactorEnabled,
  }) async {
    return guard(() async {
      final uid = _uid;
      if (uid == null) return const Left(UnexpectedFailure('You are not signed in.'));
      // twoFactor is persisted server-side; faceId is device-local and only
      // reflected back in the returned state.
      final model = await _datasource.updateSecurity(
        userId: uid,
        twoFactorEnabled: twoFactorEnabled,
      );
      return Right(model.toProfileData().copyWith(faceIdEnabled: faceIdEnabled));
    });
  }
}
