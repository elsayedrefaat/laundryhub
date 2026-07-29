# Sprint 2 Report — Architecture Refactoring

Scope: the five Sprint 2 tasks (centralize failure handling, centralize Edge
Function parsing, DI modules, static analysis, repository cleanup). No Sprint
3 work (a11y, responsiveness, realtime, Freezed migration, full string
extraction, etc.) was started.

## Summary

Before writing any code, every repository, every datasource, every DI module,
and the current `analysis_options.yaml` were read and cross-checked against
`Sprint1_Report.md`. That audit found that **Tasks 1, 2, and 3 were already
fully and correctly implemented** by the earlier "no-SDK" pass (see
`CHANGELOG.md`'s Phase 2) and verified clean by Sprint 1's real toolchain run:
every one of the 7 repositories already uses one shared `SupabaseFailureMapper`
mixin with no local `_guard`, every datasource that calls an Edge Function or
RPC already uses the one shared `RpcResponse` parser with no manual envelope
parsing, and DI is already split into 8 documented, non-overlapping,
non-circular feature modules behind a thin `injection_container.dart`
orchestrator. Rewriting any of that would have violated "never rewrite working
code" for no benefit, so none of it was touched.

Sprint 2's real work was therefore: (1) verify those three systems hold up
under `flutter analyze`/`flutter test` rather than just on inspection, (2)
strengthen `analysis_options.yaml` further per Task 4 and fix what surfaced,
(3) do the Task 5 cleanup pass (found nothing worth removing — see below), and
(4) discover and fix a real, previously-invisible formatting-configuration gap
that `dart format .` exposed.

## Architecture Changes

**None.** No repository, datasource, DI module, or public API was rewritten,
restructured, or had its contract changed. Clean Architecture and
feature-first structure are exactly as they were entering this sprint. The
only structural addition is a `formatter:` section in `analysis_options.yaml`
(see below) — configuration, not architecture.

### Why no Task 1/2/3 changes were needed
- **Failure handling (Task 1):** `lib/core/error/failure_mapper.dart`'s
  `SupabaseFailureMapper.guard<T>()` is mixed into all 7 repositories
  (`auth`, `profile`, `addresses`, `home`, `notifications`, `orders`,
  `create_order`); none has a local `_guard`/try-catch. Confirmed by reading
  every repository file directly.
- **Edge Function parsing (Task 2):** `lib/core/network/rpc_response.dart`'s
  `RpcResponse.dataMap`/`ensureSuccess`/`rpcDataMap` are the only places any
  datasource touches the `{success, data, error}` (Edge Function) or
  `{ok, data, error}` (direct RPC) envelope shape — `orders_datasource.dart`,
  `create_order_datasource.dart`, and `addresses_datasource.dart` all call
  into it; the other four datasources do plain table reads/writes and have no
  envelope to parse in the first place.
- **DI modules (Task 3):** `lib/di/modules/` has one file per feature
  (`core`, `auth`, `profile`, `addresses`, `home`, `orders`, `create_order`,
  `notifications`); `injection_container.dart` is exactly the thin
  orchestrator the task asked for — it only calls each `registerXModule(getIt)`
  in dependency order (documented in each module's doc comment: Profile +
  Addresses before Home; Addresses before Create Order). Cross-checked every
  module's registrations against every other module's: no type is registered
  twice, and dependencies only point one way (Home → Profile/Addresses,
  Create Order → Addresses) — no circular graph.

### Task 4 — static analysis, strengthened
`analysis_options.yaml` already had `strict-casts`, `strict-inference`,
`strict-raw-types`, `avoid_dynamic_calls`, `exhaustive_cases`, and
`unnecessary_lambdas` from Sprint 1. Added, and fixed every issue each one
surfaced:
- `avoid_type_to_string`, `unnecessary_null_checks`, `noop_primitive_operations`
  — correctness-adjacent rules with no churn risk.
- `avoid_print` — zero call sites in the codebase, so zero-cost to enable.
- `prefer_relative_imports` — formalizes the codebase's existing relative-import
  convention (the deliberate opposite of the still-deferred
  `always_use_package_imports` — seedocs/TECH_DEBT.md; that one would require
  rewriting imports project-wide and stays a Sprint 3+ migration).

`unawaited_futures`, `require_trailing_commas`, and `always_use_package_imports`
remain deferred, per the existing documented reasoning in
`analysis_options.yaml` and `docs/TECH_DEBT.md` §8 — each is a separate,
large, mechanical migration, not a "strengthen the lints" change.

### An unplanned but necessary fix: formatter width
Running `dart format .` (a required validation step) revealed that the
project has **no `page_width` configured**, so the default formatter
reflowed 163 files to 80 columns — a huge, unrelated diff, and a direct
violation of "never rewrite working code." Inspection showed the codebase
was actually written to a consistent ~100-column line length throughout.
Rather than accept that mass rewrite, `analysis_options.yaml` now pins
`formatter: page_width: 100`; re-running `dart format .` against that setting
converges the codebase back to its original width (confirmed by a second,
no-op `dart format .` run reporting "0 changed"). This is exactly the kind
of tooling-consistency gap Task 4 asks to close, so it's recorded as part of
this task rather than as a separate, unrequested one.

### Task 5 — repository cleanup
Read all 7 repositories and all 7 datasources end-to-end looking for
duplicated helpers, dead methods, unused imports, and unnecessary
abstractions. Found none worth removing:
- The one small duplicated *pattern* (`Map<String, dynamic>.from(row)` to
  normalize a PostgREST row) appears in 6 files, but it's a one-line
  built-in-type idiom, not duplicated business logic — extracting it into a
  `core/` helper would be exactly the "unnecessary abstraction" the task says
  not to introduce, for a line that's already maximally simple.
- `SupabaseOrdersRepository._embeddedList` looked like a candidate for
  extraction, but it's used only within that one file — not actually
  duplicated elsewhere.
- No unused imports, dead methods, or leftover duplicated `_guard`/parsing
  code were found anywhere (confirmed by both direct reading and a clean
  `flutter analyze`, which would flag unused imports on its own).

## Files Modified, grouped by feature

**Core / tooling**
- `analysis_options.yaml` — added `formatter: page_width: 100` and 5 more
  lints (`avoid_type_to_string`, `unnecessary_null_checks`,
  `noop_primitive_operations`, `avoid_print`, `prefer_relative_imports`).

**Auth**
- `lib/features/auth/presentation/widgets/auth_scaffold.dart` — removed a
  no-op `.toDouble()` after `.clamp()` (already `double`); added braces to a
  multi-line `if` (`curly_braces_in_flow_control_structures`).
- `lib/features/auth/data/repositories/supabase_auth_repository.dart` —
  added braces to a multi-line `if`.

**Onboarding**
- `lib/features/onboarding/presentation/widgets/onboarding_illustration.dart`
  — removed the same no-op `.toDouble()` pattern.

**Orders**
- `lib/features/orders/data/mappers/order_mapper.dart` — added braces to
  three multi-line `if` statements.

**Formatting only** (line-wrapping to the now-configured 100-column width;
no semantic changes) — the remaining ~130 files touched by `dart format .`
across every feature, `core/`, `design_system/`, `di/`, `routing/`, and
`test/`.

No file in `lib/features/*/domain/` or `*/data/repositories/` (besides the
brace/`.toDouble()` fixes above) or any DI module needed a content change.

## Technical Debt Removed

- Two dead `.toDouble()` no-ops on values already statically `double`
  (`auth_scaffold.dart`, `onboarding_illustration.dart`).
- Four `if` statements whose multi-line bodies weren't brace-wrapped
  (a real, if minor, readability/correctness-adjacent debt item — an
  unbraced multi-line `if` is exactly the shape that invites an "if you add
  a second statement here, it silently falls outside the condition" bug
  later).
- The formatter-width gap itself: every future `dart format .` run (by a
  human or CI) will now match the project's actual style instead of silently
  drifting the whole codebase toward 80 columns one file at a time.

No duplicated failure-handling, RPC-parsing, or DI-registration code existed
to remove — that debt was already paid down before this sprint (see
Architecture Changes above).

## Analyzer

```
flutter analyze
Analyzing laundry_app...
No issues found! (ran in 6.3s)
```

## Tests

```
flutter test
...
00:12 +119: All tests passed!
```

119 tests, 0 failures, 0 skips — identical count to Sprint 1; no test needed
updating or adding, since no public API or behavior changed.

```
dart format .
Formatted 219 files (0 changed) in 1.35 seconds.
```

## Remaining Work (Sprint 3 only)

Carried over from `docs/TECH_DEBT.md`, unchanged by this pass — not started,
not touched:
- Finish the localization string-extraction migration; add French
  translations.
- Accessibility sweep (`Semantics`, focus order, contrast, non-color status
  cues).
- Responsiveness pass (replace fixed pixel dimensions with
  `LayoutBuilder`/`MediaQuery`-driven sizing).
- Distinct pickup/delivery address selection in Create Order.
- Migrate `core/utils/copy_with.dart`'s sentinel pattern to Freezed (would
  need a `build_runner` step — an explicit, deferred trade-off from Sprint 1).
- Wire Supabase Realtime for live order tracking (`orders`/
  `order_status_events`).
- The three deferred stricter lints (`unawaited_futures`,
  `require_trailing_commas`, `always_use_package_imports`) as their own
  analyzer-verified migration.
- Repository/datasource tests with mocked datasources, and golden tests for
  design-system widgets — testing depth is still thin below the
  cubit/use-case layer.
- Pre-existing product gaps: no payments, no push dispatch, no
  membership-tier earning rules, help/chat/FAQ and change-password are
  no-ops.

Stopping here, as instructed — Sprint 3 has not been started.
