import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/profile/domain/entities/profile_data.dart';
import 'package:laundry_app/features/profile/domain/repositories/profile_repository.dart';
import 'package:laundry_app/features/profile/domain/usecases/get_profile.dart';
import 'package:mocktail/mocktail.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

void main() {
  late MockProfileRepository repository;
  late GetProfile useCase;

  setUp(() {
    repository = MockProfileRepository();
    useCase = GetProfile(repository);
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
    language: 'English',
    faceIdEnabled: true,
    twoFactorEnabled: false,
    appVersion: 'Cleanzy v1.2.0',
  );

  test('delegates to ProfileRepository.getProfile and returns its result', () async {
    when(() => repository.getProfile()).thenAnswer((_) async => const Right(profileData));

    final result = await useCase(const NoParams());

    expect(result, const Right<Failure, ProfileData>(profileData));
    verify(() => repository.getProfile()).called(1);
  });

  test('propagates a Failure from the repository unchanged', () async {
    const failure = UnexpectedFailure();
    when(() => repository.getProfile()).thenAnswer((_) async => const Left(failure));

    final result = await useCase(const NoParams());

    expect(result, const Left<Failure, ProfileData>(failure));
  });
}
