import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/addresses/domain/entities/saved_address.dart';
import 'package:laundry_app/features/addresses/domain/repositories/addresses_repository.dart';
import 'package:laundry_app/features/addresses/domain/usecases/delete_address.dart';
import 'package:laundry_app/features/addresses/domain/usecases/get_default_address.dart';
import 'package:laundry_app/features/addresses/domain/usecases/get_saved_addresses.dart';
import 'package:laundry_app/features/addresses/domain/usecases/save_address.dart';
import 'package:laundry_app/features/addresses/domain/usecases/set_default_address.dart';
import 'package:mocktail/mocktail.dart';

class MockAddressesRepository extends Mock implements AddressesRepository {}

void main() {
  late MockAddressesRepository repository;

  setUp(() {
    repository = MockAddressesRepository();
  });

  const address = SavedAddress(
    id: 'work',
    label: 'Work',
    streetAddress: 'Ave, 138 Albania',
    city: 'Fes Medina, 30000',
  );

  test('GetSavedAddresses delegates to AddressesRepository.getAddresses', () async {
    when(() => repository.getAddresses()).thenAnswer((_) async => const Right([address]));

    final result = await GetSavedAddresses(repository)(const NoParams());

    expect(result, const Right<Failure, List<SavedAddress>>([address]));
    verify(() => repository.getAddresses()).called(1);
  });

  test('SaveAddress passes params through to AddressesRepository.saveAddress', () async {
    when(
      () =>
          repository.saveAddress(id: null, label: 'Gym', streetAddress: '12 Main St', city: 'Fes'),
    ).thenAnswer((_) async => const Right([address]));

    final result = await SaveAddress(repository)(
      const SaveAddressParams(label: 'Gym', streetAddress: '12 Main St', city: 'Fes'),
    );

    expect(result, const Right<Failure, List<SavedAddress>>([address]));
    verify(
      () =>
          repository.saveAddress(id: null, label: 'Gym', streetAddress: '12 Main St', city: 'Fes'),
    ).called(1);
  });

  test('GetDefaultAddress delegates to AddressesRepository.getDefaultAddress', () async {
    when(() => repository.getDefaultAddress()).thenAnswer((_) async => const Right(address));

    final result = await GetDefaultAddress(repository)(const NoParams());

    expect(result, const Right<Failure, SavedAddress?>(address));
    verify(() => repository.getDefaultAddress()).called(1);
  });

  test('GetDefaultAddress propagates a null (no default set) result unchanged', () async {
    when(() => repository.getDefaultAddress()).thenAnswer((_) async => const Right(null));

    final result = await GetDefaultAddress(repository)(const NoParams());

    expect(result, const Right<Failure, SavedAddress?>(null));
  });

  test('DeleteAddress delegates to AddressesRepository.deleteAddress with the given id', () async {
    when(() => repository.deleteAddress('work')).thenAnswer((_) async => const Right([]));

    final result = await DeleteAddress(repository)('work');

    expect(result, const Right<Failure, List<SavedAddress>>([]));
    verify(() => repository.deleteAddress('work')).called(1);
  });

  test(
    'SetDefaultAddress delegates to AddressesRepository.setDefaultAddress with the given id',
    () async {
      when(
        () => repository.setDefaultAddress('work'),
      ).thenAnswer((_) async => const Right([address]));

      final result = await SetDefaultAddress(repository)('work');

      expect(result, const Right<Failure, List<SavedAddress>>([address]));
      verify(() => repository.setDefaultAddress('work')).called(1);
    },
  );
}
