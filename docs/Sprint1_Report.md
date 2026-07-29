# Sprint 1 Report — Production-Safety Pass

Scope: the six items assigned for Sprint 1 only (copyWith nullable bugs,
GoRouter auth guard, Splash flow, onboarding persistence, unused dependencies,
pricing inconsistency). No later-phase work (full string extraction, a11y,
responsiveness, realtime, DI-module redesign, etc. — see `TECH_DEBT.md`) was
started or touched.

## Starting point

A prior pass (documented in `CHANGELOG.md`, `ARCHITECTURE_REPORT.md`,
`FINAL_SCORE.md`) had already **written** fixes for all six Sprint 1 items,
but explicitly flagged that it was done **without the Dart/Flutter SDK
available** — nothing had ever been compiled, analyzed, or tested
(`TECH_DEBT.md §1`, marked BLOCKER). This session's job was that verification
pass: find a working toolchain, run it for real, and fix whatever it surfaced.

Flutter was not on `PATH` in the shell tools available here, but was located
at `E:\flutter` (via `android/local.properties`). Once invoked directly
(`E:\flutter\bin\flutter.bat`), `flutter pub get`, `flutter analyze`, and
`flutter test` all ran successfully — so unlike the prior pass, every result
below is a real, executed result, not a manual-inspection estimate.

## Verification of the six Sprint 1 items

All six were confirmed **correctly implemented** by the prior pass on code
reading, and now also **confirmed by a passing, real test run**:

1. **copyWith nullable bugs** — `core/utils/copy_with.dart`'s `keep` sentinel +
   `resolve<T>()`, applied to `CreateOrderDraft`, `CreateOrderState`, and
   `TrackedOrder`. `CreateOrderCubit.removePromo()` now genuinely clears both
   `promoCode` and `promoDiscount`. Covered by `test/core/utils/copy_with_test.dart`
   (4 tests, passing).
2. **GoRouter auth guard** — `routing/auth_guard.dart`'s pure `resolveAuthRedirect()`
   + `go_router_refresh_stream.dart` + `createAppRouter()` factory wired to
   `AuthCubit` in `main.dart`. Covered by `test/routing/auth_guard_test.dart`
   (7 tests) and the end-to-end flows in `test/widget_test.dart` (2 tests) —
   all passing.
3. **Splash flow** — `SplashPage._goToNextScreen()` checks `AuthCubit` state,
   then `OnboardingStore.hasSeenOnboarding`, before navigating; no more
   unconditional Splash → Onboarding.
4. **Onboarding persistence** — `core/storage/onboarding_store.dart`
   (`SharedPreferences`-backed) + `OnboardingPage._finish()` calling
   `markSeen()` before navigating to Login.
5. **Unused dependencies** — `dio`, `connectivity_plus`, `json_annotation`
   removed from `pubspec.yaml`; `flutter_localizations` and
   `shared_preferences` added and are both genuinely used (confirmed via
   `flutter analyze` finding zero unused-import/dependency issues).
6. **Pricing inconsistency** — `CreateOrderState.pricingStatus` +
   `CreateOrderCubit._loadPricing()` gate the Review step's price breakdown;
   it now renders a skeleton (or a Retry affordance on error) until real
   `app_settings` pricing has loaded, never the stale `10`/`0.08` defaults.

No production logic in these six areas needed correction — the defects the
verification pass found were entirely in **tests**, not app code (see below).

## Files changed this pass, and why

**Fixed real analyzer errors (compile errors):**
- `test/features/auth/presentation/cubit/auth_cubit_test.dart` — added
  `MockLoginAsGuest` and updated `buildCubit()`'s argument list. `AuthCubit`
  gained a `LoginAsGuest` constructor parameter from unrelated work earlier in
  this same session (the guest-login feature); this test hadn't been updated
  to match and no longer compiled.

**Fixed real analyzer warnings (`strict-inference`, from `analysis_options.yaml`):**
- `lib/features/addresses/data/datasources/addresses_datasource.dart` —
  `_client.rpc(...)` needed an explicit `<dynamic>` type argument.
- `test/core/network/rpc_response_test.dart` — a `Map` literal needed an
  explicit `<String, dynamic>` type argument.

**Fixed real test failures:**
- `test/features/create_order/presentation/cubit/create_order_cubit_test.dart` —
  two tests in the `'pickup must always be before delivery'` group hardcoded
  absolute dates (`2026-07-13`/`14`/`15`/`20`) and relied on the cubit's
  `DateTime.now()`-seeded default pickup/delivery slots being *earlier* than
  those hardcoded dates. Real time has since passed July 2026, so the cubit's
  own (correct) "delivery can't precede pickup" clamp now fires against the
  test's assumptions, breaking them — a time-bomb test bug, not a production
  bug. Fixed by seeding a fixed `CreateOrderState` directly (`seed:`) instead
  of relying on `DateTime.now()`-derived defaults, so the tests are no longer
  wall-clock-dependent.
- `test/widget_test.dart` — both end-to-end tests failed to find their
  expected first-screen text (`'Cleanzy'`, `'Welcome Back!'`). `GoRouter`
  needs one extra pump after `pumpWidget()` to resolve its initial location
  through `redirect` (a known testing gotcha, even though this app's redirect
  is synchronous) before the first route's widget tree actually builds. Added
  `await tester.pump();` immediately after `pumpWidget()` in both tests.

**Fixed `prefer_const_constructors` / `unnecessary_lambdas` info-level lints**
(pre-existing code, not part of the six Sprint 1 items, but required to reach
a genuinely clean `flutter analyze` per the task's requirements):
- `lib/features/addresses/presentation/pages/add_edit_address_page.dart`
- `lib/features/addresses/presentation/pages/saved_addresses_page.dart`
- `lib/features/addresses/presentation/widgets/address_card.dart`
- `lib/features/auth/presentation/widgets/auth_scaffold.dart`
- `lib/features/create_order/presentation/pages/review_page.dart`
- `lib/features/create_order/presentation/widgets/bag_option_tile.dart`
- `lib/features/create_order/presentation/widgets/order_confirmation_dialog.dart`
- `lib/features/home/presentation/widgets/active_order_section.dart`
- `lib/features/home/presentation/widgets/pickup_location_card.dart`
- `lib/features/home/presentation/widgets/pickup_location_sheet.dart`
- `lib/features/home/presentation/widgets/quick_reorder_section.dart`
- `lib/features/orders/presentation/pages/order_detail_page.dart`
- `lib/features/orders/presentation/widgets/order_history_row.dart`
- `lib/features/profile/presentation/pages/edit_profile_page.dart`
- `test/core/utils/copy_with_test.dart` (`prefer_const_declarations`)

No architectural, Clean Architecture, feature-first, or design-system changes
were made anywhere in this pass — every edit above is either a test fix or a
mechanical `const`/type-argument addition to already-working code.

## Analyzer result

```
flutter analyze
Analyzing laundry_app...
No issues found! (ran in 6.6s)
```

## Test result

```
flutter test
...
00:14 +119: All tests passed!
```

119 tests, 0 failures, 0 skips.

## Remaining issues (explicitly out of Sprint 1 scope — not touched)

Carried over from `TECH_DEBT.md`, unchanged by this pass:
- Localization: string-extraction migration is partial (representative
  catalog only); French has a UI entry but no translations.
- Accessibility sweep (`Semantics`, focus order, contrast, non-color status
  cues) not yet applied broadly.
- Responsiveness (fixed pixel dimensions, no breakpoints) not yet applied.
- Create Order still uses one address for both pickup and delivery; no
  distinct address-picker step.
- `copyWith`'s sentinel approach trades compile-time type safety
  (`Object?` params) for zero-codegen; a future `freezed` migration would
  restore it.
- Supabase Realtime is designed server-side but not subscribed to by the
  client (`HomeCubit`/orders still one-shot reads).
- Deferred stricter lints (`unawaited_futures`, `require_trailing_commas`,
  `always_use_package_imports`) — a separate, larger migration.
- Pre-existing product gaps: no payments, no push dispatch, no
  membership-tier earning rules, help/chat/FAQ and change-password are
  no-ops.
- Repository/datasource tests with mocked datasources and golden tests for
  design-system widgets are still thin.

None of the above block Sprint 1; they are recorded here only so they aren't
mistaken for something this pass silently skipped.
