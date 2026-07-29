import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:laundry_app/core/error/failure.dart';
import 'package:laundry_app/core/error/failure_mapper.dart';

class _Harness with SupabaseFailureMapper {}

void main() {
  final harness = _Harness();

  group('SupabaseFailureMapper.guard', () {
    test('returns the Right result of a successful action unchanged', () async {
      final result = await harness.guard<int>(() async => const Right(5));
      expect(result.getOrElse((_) => -1), 5);
    });

    test('passes a returned Left through unchanged', () async {
      final result = await harness.guard<int>(() async => const Left(UnexpectedFailure('kept')));
      result.match((failure) => expect(failure.message, 'kept'), (_) => fail('expected Left'));
    });

    test('maps an arbitrary thrown exception to a generic user-safe failure', () async {
      final result = await harness.guard<int>(() async => throw Exception('raw internal detail'));
      result.match(
        (failure) => expect(failure.message, SupabaseFailureMapper.genericMessage),
        (_) => fail('expected Left'),
      );
    });

    test('maps a FormatException (bad RPC envelope) to a generic failure', () async {
      final result = await harness.guard<int>(() async => throw const FormatException('bad shape'));
      result.match(
        (failure) => expect(failure.message, SupabaseFailureMapper.genericMessage),
        (_) => fail('expected Left'),
      );
    });
  });
}
