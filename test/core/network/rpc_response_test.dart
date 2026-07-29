import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/core/network/rpc_response.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

void main() {
  group('RpcResponse.dataMap', () {
    test('returns the data object of a successful envelope', () {
      final data = RpcResponse.dataMap({
        'success': true,
        'data': {'order_number': 'CLZ-1008', 'total': 250},
      });
      expect(data['order_number'], 'CLZ-1008');
      expect(data['total'], 250);
    });

    test('throws FormatException when success is not true', () {
      expect(
        () => RpcResponse.dataMap({
          'success': false,
          'error': {'message': 'nope'},
        }),
        throwsFormatException,
      );
    });

    test('throws FormatException when data is missing or not a map', () {
      expect(() => RpcResponse.dataMap({'success': true}), throwsFormatException);
      expect(() => RpcResponse.dataMap({'success': true, 'data': 5}), throwsFormatException);
      expect(() => RpcResponse.dataMap(null), throwsFormatException);
    });
  });

  group('RpcResponse.ensureSuccess', () {
    test('does not throw on a successful envelope', () {
      expect(
        () => RpcResponse.ensureSuccess({'success': true, 'data': <String, dynamic>{}}),
        returnsNormally,
      );
    });

    test('throws FormatException otherwise', () {
      expect(() => RpcResponse.ensureSuccess({'success': false}), throwsFormatException);
      expect(() => RpcResponse.ensureSuccess('unexpected'), throwsFormatException);
    });
  });

  group('RpcResponse.rpcDataMap (direct RPC {ok,data} envelope)', () {
    test('returns the data object of an ok envelope', () {
      final data = RpcResponse.rpcDataMap({
        'ok': true,
        'data': {'id': 'a1', 'is_default': true},
      });
      expect(data['id'], 'a1');
      expect(data['is_default'], isTrue);
    });

    test('throws PostgrestException carrying the RPC error message', () {
      expect(
        () => RpcResponse.rpcDataMap({
          'ok': false,
          'error': {'code': 'not_found', 'message': 'Address not found.'},
        }),
        throwsA(
          isA<PostgrestException>().having((e) => e.message, 'message', 'Address not found.'),
        ),
      );
    });

    test('throws FormatException on an unexpected shape', () {
      expect(() => RpcResponse.rpcDataMap({'ok': true}), throwsFormatException);
      expect(() => RpcResponse.rpcDataMap(null), throwsFormatException);
    });
  });
}
