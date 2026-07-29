import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

/// Single place the project's server-response envelopes are unwrapped, so no
/// datasource re-implements the parsing. Two envelopes exist:
///
/// - **Edge Functions** (`functions.invoke`) reply `{success, data, error}` on
///   a 2xx response (a non-2xx throws `FunctionException` before reaching here)
///   — use [dataMap] / [ensureSuccess].
/// - **Direct Postgres RPCs** (`supabase.rpc(...)`) reply `{ok, data, error}`
///   (see `_err` in the SQL migrations) — use [rpcDataMap].
abstract final class RpcResponse {
  /// Returns the `data` object of a successful envelope as a typed map, or
  /// throws [FormatException] if the shape is not `{success: true, data: {…}}`.
  static Map<String, dynamic> dataMap(dynamic decoded) {
    if (decoded is Map && decoded['success'] == true && decoded['data'] is Map) {
      return Map<String, dynamic>.from(decoded['data'] as Map);
    }
    throw const FormatException('Unexpected Edge Function response shape.');
  }

  /// Asserts a successful envelope for a call whose `data` payload is not
  /// needed (e.g. a fire-and-forget write). Throws [FormatException] when
  /// `success` is not `true`.
  static void ensureSuccess(dynamic decoded) {
    if (decoded is! Map || decoded['success'] != true) {
      throw const FormatException('Unexpected Edge Function response shape.');
    }
  }

  /// Parses the `{ok, data, error}` envelope of a *direct* Postgres RPC.
  /// Returns the `data` map, throws a [PostgrestException] carrying the RPC's
  /// own error message on `{ok: false, error: {...}}` (so the repository's
  /// [SupabaseFailureMapper] surfaces it), or [FormatException] otherwise.
  static Map<String, dynamic> rpcDataMap(dynamic decoded) {
    if (decoded is Map && decoded['ok'] == true && decoded['data'] is Map) {
      return Map<String, dynamic>.from(decoded['data'] as Map);
    }
    if (decoded is Map && decoded['error'] is Map) {
      final error = Map<String, dynamic>.from(decoded['error'] as Map);
      throw PostgrestException(message: error['message'] as String? ?? 'Something went wrong.');
    }
    throw const FormatException('Unexpected RPC response shape.');
  }
}
