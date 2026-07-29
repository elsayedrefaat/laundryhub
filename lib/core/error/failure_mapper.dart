import 'package:fpdart/fpdart.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'failure.dart';

/// Single source of truth for turning Supabase / network / Edge-Function
/// exceptions into a user-safe [Failure]. Mixed into every Supabase-backed
/// repository so the exception→message mapping is defined **once** instead of
/// being copy-pasted per repository (its previous state).
///
/// [Failure.message] is guaranteed safe to show the user as-is, so the
/// presentation layer can render it directly.
mixin SupabaseFailureMapper {
  static const String genericMessage = 'Something went wrong. Please try again.';

  /// Runs [action], converting any thrown Supabase/network/Edge-Function
  /// exception into `Left(UnexpectedFailure(...))`.
  ///
  /// Handles, in order: [FunctionException] (a non-2xx Edge Function response —
  /// its `details` carries the function's own `{error: {message}}` body),
  /// [AuthException], [PostgrestException], and [FormatException] (an
  /// unexpected envelope shape from the RPC parser), falling back to a generic
  /// message for anything else so raw errors never reach the UI.
  Future<Either<Failure, T>> guard<T>(Future<Either<Failure, T>> Function() action) async {
    try {
      return await action();
    } on FunctionException catch (e) {
      return Left(UnexpectedFailure(_edgeFunctionMessage(e) ?? genericMessage));
    } on AuthException catch (e) {
      return Left(UnexpectedFailure(e.message));
    } on PostgrestException catch (e) {
      return Left(UnexpectedFailure(e.message));
    } on FormatException {
      return const Left(UnexpectedFailure(genericMessage));
    } catch (_) {
      return const Left(UnexpectedFailure(genericMessage));
    }
  }

  /// Extracts the Edge Function's own `{error: {message}}` text from a
  /// [FunctionException.details], if present.
  String? _edgeFunctionMessage(FunctionException e) {
    final details = e.details;
    if (details is Map) {
      final error = details['error'];
      if (error is Map) return error['message'] as String?;
    }
    return null;
  }
}
