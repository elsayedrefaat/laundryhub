import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/features/profile/domain/entities/profile_data.dart';
import 'package:laundry_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:laundry_app/features/profile/domain/usecases/update_profile.dart';
import 'package:mocktail/mocktail.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late MockProfileRepository repository;
  late UpdateProfile useCase;

  setUp(() {
    repository = MockProfileRepository();
    useCase = UpdateProfile(repository);
  });

  const profileData = ProfileData(
    name: 'New Name',
    avatarUrl: null,
    phoneNumber: '+212 6 12 34 56 78',
    email: 'new@example.com',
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

  test('delegates to ProfileRepository.updateProfile with the given name and email', () async {
    when(
      () => repository.updateProfile(name: 'New Name', email: 'new@example.com'),
    ).thenAnswer((_) async => const Right(profileData));

    final result = await useCase(
      const UpdateProfileParams(name: 'New Name', email: 'new@example.com'),
    );

    expect(result, const Right<Failure, ProfileData>(profileData));
    verify(() => repository.updateProfile(name: 'New Name', email: 'new@example.com')).called(1);
  });
}
