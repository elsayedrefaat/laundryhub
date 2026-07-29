/// Sentinel infrastructure for hand-written `copyWith` methods so a nullable
/// field can be *intentionally cleared* (set back to `null`) instead of the
/// classic `value ?? this.value` idiom, which makes "omit the argument" and
/// "pass null to clear" indistinguishable.
///
/// This is a deliberate, codegen-free alternative to `freezed` (which would
/// require a `build_runner` step this project does not run). It preserves
/// **full backward compatibility**: existing calls that pass a concrete value
/// keep working unchanged, calls that omit the argument keep the current value,
/// and — the fix — calls that pass `null` now clear the field.
///
/// Usage:
/// ```dart
/// Foo copyWith({Object? bar = keep}) => Foo(
///   bar: identical(bar, keep) ? this.bar : bar as String?,
/// );
/// // copyWith()            -> keeps bar
/// // copyWith(bar: 'x')    -> sets bar
/// // copyWith(bar: null)   -> clears bar   (previously impossible)
/// ```
library;

/// The canonical "argument was not provided" marker used as the default for
/// nullable `copyWith` parameters. Compared with [identical] so it can never
/// collide with a real value.
const Object keep = _KeepSentinel();

/// Private sentinel type. A dedicated type (rather than a bare `Object()`)
/// reads clearly in stack traces / debugging and cannot be produced by
/// accident elsewhere.
class _KeepSentinel {
  const _KeepSentinel();
}

/// Resolves a sentinel-guarded `copyWith` argument: returns [current] when the
/// argument was omitted (still the [keep] sentinel), otherwise the provided
/// [next] cast to [T] (which may be `null` to clear the field).
///
/// ```dart
/// promoCode: resolve<String?>(promoCode, this.promoCode),
/// ```
T resolve<T>(Object? provided, T current) => identical(provided, keep) ? current : provided as T;
