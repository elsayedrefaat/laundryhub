import 'package:bloc_test/bloc_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/profile/domain/entities/profile_data.dart';
import 'package:laundry_app/features/profile/domain/usecases/get_profile.dart';
import 'package:laundry_app/features/profile/domain/usecases/update_language.dart';
import 'package:laundry_app/features/profile/domain/usecases/update_profile.dart';
import 'package:laundry_app/features/profile/domain/usecases/update_security_settings.dart';
import 'package:laundry_app/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:laundry_app/features/profile/presentation/cubit/profile_state.dart';
import 'package:mocktail/mocktail.dart';

class MockGetProfile extends Mock implements GetProfile {}

class MockUpdateProfile extends Mock implements UpdateProfile {}

class MockUpdateLanguage extends Mock implements UpdateLanguage {}

class MockUpdateSecuritySettings extends Mock implements UpdateSecuritySettings {}

void main() {
  late MockGetProfile getProfile;
  late MockUpdateProfile updateProfile;
  late MockUpdateLanguage updateLanguage;
  late MockUpdateSecuritySettings updateSecuritySettings;

  const profileData = ProfileData(
    name: 'Ahmed Hassan',
    avatarUrl: null,
    phoneNumber: '+212 6 12 34 56 78',
    email: 'ahmed.hassan@gmail.com',
    ordersCount: 12,
    membershipTier: 'Gold',
    nextPickupLabel: 'Fri 6PM',
    savedAddressesCount: 2,
    paymentMethodLabel: 'Visa •••• 4291',
    notificationsEnabled: true,
    language: 'English',
    faceIdEnabled: true,
    twoFactorEnabled: false,
    appVersion: 'Cleanzy v1.2.0',
  );

  setUpAll(() {
    registerFallbackValue(const UpdateProfileParams(name: '', email: ''));
    registerFallbackValue(
      const UpdateSecuritySettingsParams(faceIdEnabled: false, twoFactorEnabled: false),
    );
  });

  setUp(() {
    getProfile = MockGetProfile();
    updateProfile = MockUpdateProfile();
    updateLanguage = MockUpdateLanguage();
    updateSecuritySettings = MockUpdateSecuritySettings();
  });

  ProfileCubit buildCubit() =>
      ProfileCubit(getProfile, updateProfile, updateLanguage, updateSecuritySettings);

  blocTest<ProfileCubit, ProfileState>(
    'emits [Loading, Loaded] when the use case succeeds',
    setUp: () =>
        when(() => getProfile(const NoParams())).thenAnswer((_) async => const Right(profileData)),
    build: buildCubit,
    act: (cubit) => cubit.load(),
    expect: () => [const ProfileLoading(), const ProfileLoaded(profileData)],
  );

  blocTest<ProfileCubit, ProfileState>(
    'emits [Loading, Error] when the use case fails',
    setUp: () => when(
      () => getProfile(const NoParams()),
    ).thenAnswer((_) async => const Left(UnexpectedFailure('offline'))),
    build: buildCubit,
    act: (cubit) => cubit.load(),
    expect: () => [const ProfileLoading(), const ProfileError('offline')],
  );

  blocTest<ProfileCubit, ProfileState>(
    'toggleNotifications flips notificationsEnabled on the loaded data',
    setUp: () =>
        when(() => getProfile(const NoParams())).thenAnswer((_) async => const Right(profileData)),
    build: buildCubit,
    act: (cubit) async {
      await cubit.load();
      cubit.toggleNotifications();
    },
    skip: 1,
    verify: (cubit) {
      final state = cubit.state;
      expect(state, isA<ProfileLoaded>());
      expect((state as ProfileLoaded).data.notificationsEnabled, isFalse);
    },
  );

  blocTest<ProfileCubit, ProfileState>(
    'toggleNotifications before a load is a no-op',
    build: buildCubit,
    act: (cubit) => cubit.toggleNotifications(),
    expect: () => <ProfileState>[],
  );

  test('updateProfile emits Loaded with the updated data on success', () async {
    when(() => updateProfile(any())).thenAnswer((_) async => const Right(profileData));
    final cubit = buildCubit();

    final succeeded = await cubit.updateProfile(
      name: 'Ahmed Hassan',
      email: 'ahmed.hassan@gmail.com',
    );

    expect(succeeded, isTrue);
    expect(cubit.state, const ProfileLoaded(profileData));
  });

  test('updateProfile emits Error and returns false on failure', () async {
    when(
      () => updateProfile(any()),
    ).thenAnswer((_) async => const Left(UnexpectedFailure('offline')));
    final cubit = buildCubit();

    final succeeded = await cubit.updateProfile(
      name: 'Ahmed Hassan',
      email: 'ahmed.hassan@gmail.com',
    );

    expect(succeeded, isFalse);
    expect(cubit.state, const ProfileError('offline'));
  });

  test('updateLanguage emits Loaded with the updated data on success', () async {
    when(() => updateLanguage('Arabic')).thenAnswer((_) async => const Right(profileData));
    final cubit = buildCubit();

    final succeeded = await cubit.updateLanguage('Arabic');

    expect(succeeded, isTrue);
    expect(cubit.state, const ProfileLoaded(profileData));
  });

  test('updateSecuritySettings emits Loaded with the updated data on success', () async {
    when(() => updateSecuritySettings(any())).thenAnswer((_) async => const Right(profileData));
    final cubit = buildCubit();

    final succeeded = await cubit.updateSecuritySettings(
      faceIdEnabled: true,
      twoFactorEnabled: true,
    );

    expect(succeeded, isTrue);
    expect(cubit.state, const ProfileLoaded(profileData));
  });
}
