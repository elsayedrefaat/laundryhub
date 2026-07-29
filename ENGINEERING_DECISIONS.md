# Engineering Decisions

Notable decisions and trade-offs made in this codebase, and the reasoning
behind them — including the ones a reviewer would ask about. Full ADRs for
the first two live under [`docs/architecture/`](docs/architecture/); the
rest are consolidated here from the sprint reports and
[`docs/TECH_DEBT.md`](docs/TECH_DEBT.md).

## Bundled variable fonts over `google_fonts`
**Decision:** ship Nunito (LTR) and Cairo (RTL) as bundled variable-font
assets, not fetched at runtime via the `google_fonts` package.
**Why:** the app needs to work fully offline from first launch with
identical typography; `google_fonts`' runtime-fetch model performs a
network request the first time a style renders, which breaks that
guarantee and adds a visible fallback-font flash on slow/no connectivity.
A single variable font file per family covers the whole weight (and, for
Cairo, slant) range, so this cost 2 files, not 8 static per-weight files.
See [ADR-001](docs/architecture/ADR-001-font-strategy.md).

## `Either<Failure, T>` over exceptions at the UI boundary
**Decision:** every UseCase returns `Either<Failure, T>` (fpdart); Cubits
pattern-match rather than `try/catch`.
**Why:** a thrown exception a Cubit forgets to catch crashes silently into
an unhandled zone error. A typed `Left(Failure)` is a value the caller is
statically nudged to handle. All repository-level exceptions (Postgrest,
Auth, network) funnel through one `SupabaseFailureMapper` mixin so
`Failure.message` is always guaranteed safe to render to a user — no raw
backend error strings reach the UI.

## Feature-first modules over a global layered `lib/data`/`lib/domain`
**Decision:** each feature (`lib/features/<name>/`) owns its full
`data → domain → presentation` stack, rather than one app-wide `data/`,
`domain/`, `presentation/` at the top of `lib/`.
**Why:** a feature can be read, tested, and reasoned about as a unit
without jumping across three parallel top-level trees. The trade-off is
some duplication of scaffolding (each feature has its own DI module, its
own datasource/repository pair) in exchange for locality.

## Server-authoritative pricing and order status
**Decision:** the client never computes a final order price or decides
whether a status transition is valid; it always calls a Postgres RPC
(via an Edge Function) and renders a loading skeleton until the
authoritative value returns.
**Why:** price and status are exactly the values a client shouldn't be
trusted to compute for itself — a modified APK or a replayed request must
not be able to manufacture a discount or skip a status. This is enforced
in SQL (`supabase/migrations/`), not just convention in the Dart code.

## Codegen-free `copyWith` over Freezed (revisitable)
**Decision:** entities use a hand-rolled, sentinel-object `copyWith`
(`lib/core/utils/copy_with.dart`) instead of generating immutable unions
with Freezed.
**Why:** avoids adding a `build_runner` step to the build for what the
project needs today. **Trade-off accepted knowingly:** this loses
compile-time type checking at each `copyWith` call site — a plain `Object?`
parameter type can't catch a wrong-type argument until runtime. Documented
in [`docs/TECH_DEBT.md`](docs/TECH_DEBT.md) as a deliberate,
easily-revisited choice, not an oversight.

## Repository test coverage started with `CreateOrderRepository`, not alphabetically
**Decision:** of seven repositories, `SupabaseCreateOrderRepository` was
the first (and so far only) to get full repository-layer tests — response
mapping, the catalog cache's hit/miss/failure behavior, and promo-code
validation branches (10 tests).
**Why:** it's the highest-risk repository — it's where pricing and promo
logic live, and where a caching layer was added (Sprint 4). The other six
repositories additionally require mocking
`SupabaseClient`/`GoTrueClient`/`User` for a `currentUser` access pattern
`CreateOrderRepository` doesn't have, which is why they weren't done in the
same pass. This was a risk-based prioritization, not a partial effort left
unfinished by accident.

## RTL/Arabic as a first-class target, not an afterthought
**Decision:** localization infrastructure (`AppLocalizations` +
`LocaleCubit`) and the Cairo font swap were built and tested end-to-end
(Onboarding, Auth, shared widgets) before extending string coverage to
every remaining screen.
**Why:** RTL mirroring touches layout direction, not just strings — it's
far cheaper to validate the underlying mechanism once, early, on a few
screens than to discover a systemic RTL bug after every screen has already
been migrated.

## No offline/local database yet
**Decision:** no local cache or write queue exists beyond
`SupabaseCreateOrderRepository`'s session-lived 5-minute TTL cache.
**Why:** premature to add a local store (Drift/Hive) before it's clear
which reads actually need to survive a lost connection. The repository
*interfaces* already abstract the data source, so adding a local-first
implementation later is additive, not a rewrite — this was a sequencing
decision, not a rejection of offline support.

## Deferred strict lints (`unawaited_futures`, `require_trailing_commas`, `always_use_package_imports`)
**Decision:** these three analyzer rules remain off.
**Why:** the codebase uses relative imports by convention
(`prefer_relative_imports` is enabled to enforce the opposite of
`always_use_package_imports`), and has intentional fire-and-forget
navigation/animation calls. Enabling all three would require a large,
purely mechanical migration touching close to all ~190 `lib/` files for no
behavioral benefit — a separate, explicitly-scoped task rather than a
quiet toggle.
