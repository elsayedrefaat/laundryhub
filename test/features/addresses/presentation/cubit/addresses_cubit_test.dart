import 'package:bloc_test/bloc_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/usecases/usecase.dart';
import 'package:laundry_app/features/addresses/domain/entities/saved_address.dart';
import 'package:laundry_app/features/addresses/domain/usecases/get_saved_addresses.dart';
import 'package:laundry_app/features/addresses/domain/usecases/save_address.dart';
import 'package:laundry_app/features/addresses/presentation/cubit/addresses_cubit.dart';
import 'package:laundry_app/features/addresses/presentation/cubit/addresses_state.dart';
import 'package:mocktail/mocktail.dart';

class MockGetSavedAddresses extends Mock implements GetSavedAddresses {}

class MockSaveAddress extends Mock implements SaveAddress {}

void main() {
  late MockGetSavedAddresses getSavedAddresses;
  late MockSaveAddress saveAddress;

  setUpAll(() {
    registerFallbackValue(const SaveAddressParams(label: '', streetAddress: '', city: ''));
  });

  const address = SavedAddress(
    id: 'work',
    label: 'Work',
    streetAddress: 'Ave, 138 Albania',
    city: 'Fes Medina, 30000',
  );

  setUp(() {
    getSavedAddresses = MockGetSavedAddresses();
    saveAddress = MockSaveAddress();
  });

  blocTest<AddressesCubit, AddressesState>(
    'emits [Loading, Loaded] when load succeeds',
    setUp: () => when(
      () => getSavedAddresses(const NoParams()),
    ).thenAnswer((_) async => const Right([address])),
    build: () => AddressesCubit(getSavedAddresses, saveAddress),
    act: (cubit) => cubit.load(),
    expect: () => [
      const AddressesLoading(),
      const AddressesLoaded([address]),
    ],
  );

  blocTest<AddressesCubit, AddressesState>(
    'emits [Loading, Error] when load fails',
    setUp: () => when(
      () => getSavedAddresses(const NoParams()),
    ).thenAnswer((_) async => const Left(UnexpectedFailure('offline'))),
    build: () => AddressesCubit(getSavedAddresses, saveAddress),
    act: (cubit) => cubit.load(),
    expect: () => [const AddressesLoading(), const AddressesError('offline')],
  );

  blocTest<AddressesCubit, AddressesState>(
    'saveAddress emits Loaded with the updated list on success',
    setUp: () => when(() => saveAddress(any())).thenAnswer((_) async => const Right([address])),
    build: () => AddressesCubit(getSavedAddresses, saveAddress),
    act: (cubit) => cubit.saveAddress(
      label: 'Work',
      streetAddress: 'Ave, 138 Albania',
      city: 'Fes Medina, 30000',
    ),
    expect: () => [
      const AddressesLoaded([address]),
    ],
  );

  blocTest<AddressesCubit, AddressesState>(
    'saveAddress emits Error on failure',
    setUp: () => when(
      () => saveAddress(any()),
    ).thenAnswer((_) async => const Left(UnexpectedFailure('Could not save address.'))),
    build: () => AddressesCubit(getSavedAddresses, saveAddress),
    act: (cubit) => cubit.saveAddress(label: 'Work', streetAddress: '', city: ''),
    expect: () => [const AddressesError('Could not save address.')],
  );
}
