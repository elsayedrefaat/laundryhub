# Testing

## Philosophy

Tests mirror `lib/`'s structure 1:1 (`test/features/<name>/domain/`,
`test/features/<name>/presentation/`, etc.), so a source file and its test
are always easy to locate from one another. Each of the project's five
build/hardening sprints (see [`docs/`](docs)) was verified against a real
`flutter analyze` + `flutter test` run — reports describe what was checked
and confirmed, not just what was attempted.

## What's covered today

- **28 test files**, ~114 individual test/`testWidgets`/`group` blocks, across:
  - `test/core/` — error mapping (`SupabaseFailureMapper`), localization
    (`AppLocalizations` — fails the suite if any key is missing an `en` or
    `ar` translation), network (`RpcResponse` envelope parsing), utils.
  - `test/design_system/widgets/` — reusable widget behavior.
  - `test/features/<name>/domain/` — use case logic (mocking the
    `Repository` interface, never a concrete Supabase class).
  - `test/features/<name>/presentation/` — Cubit behavior via `bloc_test`
    (state sequences for load/success/failure).
  - `test/features/create_order/data/repositories/
    supabase_create_order_repository_test.dart` — the project's first
    **repository-layer** tests: response mapping, the catalog cache's
    hit/miss/failure behavior, and promo-validation branches (10 tests).
  - `test/routing/` — the `auth_guard.dart` redirect logic, tested as a pure
    function against a fake `AuthCubit` state, independent of `go_router`
    itself.

## Tooling

| Tool | Role |
|---|---|
| `flutter_test` | Base unit/widget test framework. |
| `bloc_test` | Declarative `build` → `act` → `expect` state-sequence tests for every Cubit. |
| `mocktail` | Mocking `Repository`/`Datasource` interfaces at layer boundaries — no real Supabase call in a unit test. |

## Running the suite

```bash
flutter test              # full suite
flutter test --coverage   # with lcov coverage output
flutter analyze           # static analysis — CI-equivalent gate
dart format --set-exit-if-changed .   # formatting gate
```

All four are expected to be clean (zero analyzer issues, zero failing
tests, no formatting diffs) before a PR — see
[`CONTRIBUTING.md`](CONTRIBUTING.md).

## Known gaps (tracked honestly, not hidden)

From [`docs/TECH_DEBT.md`](docs/TECH_DEBT.md):
- Six of seven repositories (`Addresses`, `Profile`, `Home`, `Orders`,
  `Notifications`, `Auth`) have no repository-level tests yet — each
  additionally requires mocking `SupabaseClient`/`GoTrueClient`/`User` for
  their `currentUser` access pattern, which is why they weren't added in
  the same pass as `CreateOrderRepository`.
- **Zero datasource-level tests** exist anywhere (the raw
  PostgREST/Edge-Function call sites) — coverage currently stops at the
  repository boundary.
- No golden tests for design-system widgets yet.
- No end-to-end integration test spanning
  auth → create order → order tracking.

See [`ENGINEERING_DECISIONS.md`](ENGINEERING_DECISIONS.md) for why
`CreateOrderRepository` was the first (and so far only) repository given
full test coverage — it's the highest-risk repository (pricing/promo
logic), not an arbitrary starting point.
