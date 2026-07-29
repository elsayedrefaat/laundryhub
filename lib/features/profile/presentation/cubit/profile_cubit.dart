import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_profile.dart';
import '../../domain/usecases/update_language.dart';
import '../../domain/usecases/update_profile.dart';
import '../../domain/usecases/update_security_settings.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(
    this._getProfile,
    this._updateProfile,
    this._updateLanguage,
    this._updateSecuritySettings,
  ) : super(const ProfileInitial());

  final GetProfile _getProfile;
  final UpdateProfile _updateProfile;
  final UpdateLanguage _updateLanguage;
  final UpdateSecuritySettings _updateSecuritySettings;

  Future<void> load() async {
    emit(const ProfileLoading());
    final result = await _getProfile(const NoParams());
    result.match(
      (failure) => emit(ProfileError(failure.message)),
      (data) => emit(ProfileLoaded(data)),
    );
  }

  /// Flips the notifications toggle optimistically. There is no backend to
  /// persist this yet — see `docs/development/technical_debt.md`.
  void toggleNotifications() {
    final state = this.state;
    if (state is! ProfileLoaded) return;
    emit(
      ProfileLoaded(state.data.copyWith(notificationsEnabled: !state.data.notificationsEnabled)),
    );
  }

  /// Saves the Edit Profile form. The Edit Profile screen owns a separate
  /// [ProfileCubit] instance from the Profile tab's (see `app_router.dart`,
  /// matching the Order Detail screen's cubit-per-route pattern), so this
  /// doesn't require an existing [ProfileLoaded] state to update from —
  /// unlike [toggleNotifications], which only ever runs from the Profile
  /// tab itself. Returns whether the save succeeded, so the form screen
  /// knows whether to pop.
  Future<bool> updateProfile({required String name, required String email}) async {
    final result = await _updateProfile(UpdateProfileParams(name: name, email: email));
    return result.match(
      (failure) {
        emit(ProfileError(failure.message));
        return false;
      },
      (data) {
        emit(ProfileLoaded(data));
        return true;
      },
    );
  }

  /// Same cubit-per-route reasoning as [updateProfile] — the Language
  /// screen persists through the repository rather than emitting locally,
  /// so the choice survives even though it's a fresh cubit instance.
  Future<bool> updateLanguage(String language) async {
    final result = await _updateLanguage(language);
    return result.match(
      (failure) {
        emit(ProfileError(failure.message));
        return false;
      },
      (data) {
        emit(ProfileLoaded(data));
        return true;
      },
    );
  }

  /// Same cubit-per-route reasoning as [updateProfile].
  Future<bool> updateSecuritySettings({
    required bool faceIdEnabled,
    required bool twoFactorEnabled,
  }) async {
    final result = await _updateSecuritySettings(
      UpdateSecuritySettingsParams(
        faceIdEnabled: faceIdEnabled,
        twoFactorEnabled: twoFactorEnabled,
      ),
    );
    return result.match(
      (failure) {
        emit(ProfileError(failure.message));
        return false;
      },
      (data) {
        emit(ProfileLoaded(data));
        return true;
      },
    );
  }
}
