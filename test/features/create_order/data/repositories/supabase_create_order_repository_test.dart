import 'package:fpdart/fpdart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/features/create_order/data/datasources/create_order_datasource.dart';
import 'package:laundry_app/features/create_order/data/models/bag_option_model.dart';
import 'package:laundry_app/features/create_order/data/models/pricing_settings_model.dart';
import 'package:laundry_app/features/create_order/data/models/service_option_model.dart';
import 'package:laundry_app/features/create_order/data/models/special_item_model.dart';
import 'package:laundry_app/features/create_order/data/repositories/supabase_create_order_repository.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

class MockCreateOrderDatasource extends Mock implements CreateOrderDatasource {}

void main() {
  late MockCreateOrderDatasource datasource;
  late SupabaseCreateOrderRepository repository;

  setUp(() {
    datasource = MockCreateOrderDatasource();
    // A fresh repository per test, so the in-memory cache never leaks
    // between tests (it lives for the repository instance's lifetime).
    repository = SupabaseCreateOrderRepository(datasource);
  });

  group('getServiceOptions', () {
    const model = ServiceOptionModel(
      slug: 'wash-and-iron',
      iconKey: 'wash_and_iron',
      title: 'Wash & Iron',
      subtitle: 'Cleaned & Pressed',
    );

    test('maps the datasource model to a domain ServiceOption', () async {
      when(() => datasource.getServiceOptions()).thenAnswer((_) async => [model]);

      final result = await repository.getServiceOptions();

      result.match((_) => fail('expected Right'), (options) {
        expect(options.single.id, 'wash-and-iron');
        expect(options.single.title, 'Wash & Iron');
        expect(options.single.subtitle, 'Cleaned & Pressed');
      });
    });

    test('caches the result — a second call within the TTL does not refetch', () async {
      when(() => datasource.getServiceOptions()).thenAnswer((_) async => [model]);

      await repository.getServiceOptions();
      await repository.getServiceOptions();
      await repository.getServiceOptions();

      verify(() => datasource.getServiceOptions()).called(1);
    });

    test('a failed fetch is not cached — the next call retries the datasource', () async {
      when(() => datasource.getServiceOptions()).thenThrow(const PostgrestException(message: 'x'));

      await repository.getServiceOptions();
      when(() => datasource.getServiceOptions()).thenAnswer((_) async => [model]);
      final result = await repository.getServiceOptions();

      verify(() => datasource.getServiceOptions()).called(2);
      expect(result.isRight(), isTrue);
    });

    test('maps a thrown exception to a safe Failure via the shared mapper', () async {
      when(
        () => datasource.getServiceOptions(),
      ).thenThrow(const PostgrestException(message: 'db exploded'));

      final result = await repository.getServiceOptions();

      expect(result, const Left<Failure, dynamic>(UnexpectedFailure('db exploded')));
    });
  });

  group('getBagOptions', () {
    const model = BagOptionModel(slug: 'medium', title: 'Medium Bag', price: 25);

    test('maps and caches', () async {
      when(() => datasource.getBagOptions()).thenAnswer((_) async => [model]);

      final first = await repository.getBagOptions();
      await repository.getBagOptions();

      verify(() => datasource.getBagOptions()).called(1);
      first.match((_) => fail('expected Right'), (bags) {
        expect(bags.single.id, 'medium');
        expect(bags.single.price, 25);
      });
    });
  });

  group('getSpecialItems', () {
    const model = SpecialItemModel(slug: 'blanket', name: 'Blanket', price: 8);

    test('maps and caches', () async {
      when(() => datasource.getSpecialItems()).thenAnswer((_) async => [model]);

      await repository.getSpecialItems();
      await repository.getSpecialItems();

      verify(() => datasource.getSpecialItems()).called(1);
    });
  });

  group('getPricingSettings', () {
    const model = PricingSettingsModel(shipping: 30, taxRate: 0.14);

    test('maps and caches', () async {
      when(() => datasource.getPricingSettings()).thenAnswer((_) async => model);

      final first = await repository.getPricingSettings();
      await repository.getPricingSettings();

      verify(() => datasource.getPricingSettings()).called(1);
      first.match((_) => fail('expected Right'), (pricing) {
        expect(pricing.shipping, 30);
        expect(pricing.taxRate, 0.14);
      });
    });
  });

  group('validatePromoCode', () {
    test('returns the discount amount when the backend reports the code as valid', () async {
      when(
        () => datasource.validatePromo(
          code: 'SAVE20',
          bagSlug: any(named: 'bagSlug'),
          specialItems: any(named: 'specialItems'),
        ),
      ).thenAnswer((_) async => {'valid': true, 'discount_amount': 20});

      final result = await repository.validatePromoCode(code: 'SAVE20');

      expect(result, const Right<Failure, double>(20.0));
    });

    test('returns a Failure with the backend message when the code is invalid', () async {
      when(
        () => datasource.validatePromo(
          code: 'NOPE',
          bagSlug: any(named: 'bagSlug'),
          specialItems: any(named: 'specialItems'),
        ),
      ).thenAnswer((_) async => {'valid': false, 'message': 'This code has expired.'});

      final result = await repository.validatePromoCode(code: 'NOPE');

      expect(result, const Left<Failure, double>(UnexpectedFailure('This code has expired.')));
    });

    test('falls back to a generic message when the backend omits one', () async {
      when(
        () => datasource.validatePromo(
          code: 'NOPE',
          bagSlug: any(named: 'bagSlug'),
          specialItems: any(named: 'specialItems'),
        ),
      ).thenAnswer((_) async => {'valid': false});

      final result = await repository.validatePromoCode(code: 'NOPE');

      expect(
        result,
        const Left<Failure, double>(
          UnexpectedFailure('This promo code is invalid or has expired.'),
        ),
      );
    });
  });
}
