import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/features/profile/domain/entities/profile_data.dart';
import 'package:laundry_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:laundry_app/features/profile/domain/usecases/update_language.dart';
import 'package:mocktail/mocktail.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late MockProfileRepository repository;
  late UpdateLanguage useCase;

  setUp(() {
    repository = MockProfileRepository();
    useCase = UpdateLanguage(repository);
  });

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
    language: 'Arabic',
    faceIdEnabled: true,
    twoFactorEnabled: false,
    appVersion: 'Cleanzy v1.2.0',
  );

  test('delegates to ProfileRepository.updateLanguage with the given language', () async {
    when(
      () => repository.updateLanguage('Arabic'),
    ).thenAnswer((_) async => const Right(profileData));

    final result = await useCase('Arabic');

    expect(result, const Right<Failure, ProfileData>(profileData));
    verify(() => repository.updateLanguage('Arabic')).called(1);
  });
}
