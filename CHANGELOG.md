# Changelog

All notable changes to this project are documented here, following
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/) conventions.
Each entry links to the sprint report with the full file-by-file detail —
this file is the scannable summary.

## [Unreleased]

### Fixed
- `ActiveOrderSection` (Home's Active Order card): a `RenderFlex` overflow
  on the order number/pickup-time column when it collided with the status
  badge, found while capturing real application screenshots. Fixed by
  wrapping the text column in `Expanded` and truncating both lines with
  `maxLines: 1` + `TextOverflow.ellipsis`. Verified with `flutter analyze`
  (0 issues) and `flutter test` (131/131 passing) after the change.

### Added
- Thirteen real application screenshots in `docs/screenshots/` — every
  screen from the original requested list except `dashboard.png` (no such
  screen exists in this app) — embedded in the README's Application
  Preview: Splash, Onboarding, Login, Home, all four Create Order steps,
  Order Placed, Order Tracking, Profile, and Notifications. `home.png` was
  captured after the overflow fix above and confirms it renders cleanly.
  Remaining nice-to-haves (Sign Up, Settings, responsive/loading/empty/error
  states, demo GIF) tracked in `docs/screenshots/README.md`.

## [Public Release] — 2026-07-30

Extracted from the private source repository into this standalone public
repository, with a fresh commit history. No application behavior changed.

### Added
- Twelve top-level docs: `ARCHITECTURE.md`, `FEATURES.md`, `TECH_STACK.md`,
  `TESTING.md`, `ROADMAP.md`, `SECURITY.md`, `CODE_OF_CONDUCT.md`,
  `NOTICE.md`, `ENGINEERING_DECISIONS.md`, plus rewrites of `README.md`,
  `CONTRIBUTING.md`, and this file.
- `.github/ISSUE_TEMPLATE/` (bug report, feature request) and
  `.github/PULL_REQUEST_TEMPLATE.md`.
- A GitHub Discussions recommendation in `CONTRIBUTING.md`.

### Changed
- `LICENSE` replaced with a proprietary, all-rights-reserved license (see
  `NOTICE.md` for what this means for contributions).
- Personal local-machine paths in `clean_and_run.bat`, `start_emulator.bat`,
  and `fix_emu.ps1` genericized.

### Removed
- `supabase/.temp/` — a Supabase CLI local link-state cache that had been
  accidentally tracked in the private repository before it was gitignored,
  containing that project's live reference/connection info. It is
  CLI-regenerated and not needed to build or run the app. See
  `SECURITY.md`.

Full detail: this repository's own commit history (see `git log`).

## [Sprint 5] — Production Release & Portfolio Polish

Documentation and repository-hygiene pass. No product behavior changed.

### Added
- `LICENSE` (MIT), `CONTRIBUTING.md`, `docs/Architecture_Diagrams.md`
  (Mermaid diagrams for every major subsystem), `docs/Release_Report.md`,
  `docs/Release_Checklist.md`, `docs/Portfolio_Review.md`.
- README badges (Flutter, architecture, state management, backend, tests,
  analyzer, license) and a `Contributing`/`License` section.

### Changed
- `README.md`, `CHANGELOG.md` (this file), `docs/ARCHITECTURE_REPORT.md`,
  `docs/TECH_DEBT.md`, `docs/FINAL_SCORE.md` rewritten to reflect the
  current, verified state of the repository after Sprints 1–4, rather than
  the original pre-verification snapshot.

### Removed
- Two stray, untracked debug screenshots left over from an earlier
  troubleshooting session (`flutter_01.png`, `flutter_02.png`) — unreferenced
  by any code or documentation.

Full detail: `docs/Release_Report.md`.

---

## [Sprint 4] — Performance, Scalability & Engineering Excellence

### Added
- `buildWhen` predicates on all 9 `BlocBuilder<CreateOrderCubit, ...>` call
  sites across the four Create Order steps, isolating rebuilds to the exact
  state fields each one renders (previously any state change rebuilt every
  builder on the page).
- A bounded, 5-minute TTL in-memory cache in `SupabaseCreateOrderRepository`
  for the four admin-managed catalog/pricing reads (services, bags, special
  items, pricing settings) — a failed fetch is never cached, so a transient
  error doesn't lock in a permanent failure.
- `test/features/create_order/data/repositories/supabase_create_order_repository_test.dart`
  (10 tests) — the first repository-layer tests in the project, covering
  mapping, the new cache's hit/miss/failure behavior, and promo-code
  validation branches.
- A documented scalability review (new roles, larger datasets, offline,
  web/desktop) grounded in the actual codebase.

### Verified (audited, no change needed)
- Every Cubit's loading lifecycle, error handling, and emit pattern.
- Every `TextEditingController`/`PageController`/`StreamSubscription`/`Timer`
  in the codebase has a matching `dispose()`/`close()` — no leaks found.

Full detail: `docs/Sprint4_Report.md`.

---

## [Sprint 3] — Product Experience & Design System

### Added
- Full localization (`AppLocalizations` + `{placeholder}` substitution) for
  Onboarding and Auth (every string, validator, dialog, snackbar) and the
  shared `ErrorState`/order-confirmation-dialog widgets — inherited by every
  screen that uses them.
- `AppColors.warningSubtle` / `AppColorsTheme.warningSubtle` — a design
  token promoted from a color independently hardcoded in two features
  (Notifications, Add Address), eliminating the duplication.
- Touch-target and RTL fixes: `OnboardingNextButton`'s tap target raised to
  the 48dp minimum without changing its visible size; `AuthTextField`'s
  prefix-icon padding changed from `left`/`right` to `start`/`end` so it
  mirrors correctly under Arabic RTL.
- Responsive scaling for the splash screen's logo lockup (previously fixed
  86×94px).
- A regression test asserting every English localization key has a
  matching, non-empty Arabic translation.

Full detail: `docs/Sprint3_Report.md`.

---

## [Sprint 2] — Architecture Refactoring

Audited failure handling, Edge Function parsing, and dependency injection
against the tasks below — found all three **already correctly implemented**
by the initial upgrade pass, so nothing was rewritten. Real work: verifying
that under a real toolchain, strengthening `analysis_options.yaml` further,
and fixing a formatter-configuration gap.

### Added
- 5 additional lints (`avoid_type_to_string`, `unnecessary_null_checks`,
  `noop_primitive_operations`, `avoid_print`, `prefer_relative_imports`).
- `formatter: page_width: 100` in `analysis_options.yaml` — without it,
  `dart format .` was silently reflowing the entire ~100-column codebase to
  Dart's 80-column default on every run.

### Fixed
- Two dead `.toDouble()` no-ops and four unbraced multi-line `if`
  statements the new lints surfaced.

### Confirmed already correct (no change made)
- One `SupabaseFailureMapper` mixin used by all 7 repositories.
- One `RpcResponse` parser used by every datasource that touches an Edge
  Function/RPC envelope.
- `lib/di/modules/` already split into 8 non-overlapping, non-circular,
  documented feature modules behind a thin orchestrator.

Full detail: `docs/Sprint2_Report.md`.

---

## [Sprint 1] — Production-Safety Verification

The initial "upgrade to production quality" pass (see **Initial upgrade**
below) was implemented **without the Dart/Flutter SDK available** — nothing
had ever been compiled, analyzed, or run. This sprint located a working
toolchain and ran it for real, fixing what it actually surfaced.

### Fixed
- A test suite that no longer compiled (`AuthCubit` had gained a
  `LoginAsGuest` parameter from unrelated work; the test wasn't updated).
- Two `strict-inference` warnings (missing explicit generic type arguments).
- Two tests with hardcoded absolute dates that broke once real time passed
  them — a test time-bomb, not a production bug — fixed by seeding fixed
  state directly instead of relying on `DateTime.now()`-derived defaults.
- Two `widget_test.dart` tests needed an extra `pump()` for GoRouter's
  initial redirect to resolve before asserting on the first screen.
- ~26 pre-existing `prefer_const_constructors`/`unnecessary_lambdas` info
  lints across 14 files.

### Verified
- All six of the initial upgrade's "critical" items (below) were confirmed
  **correctly implemented** by reading the code, then confirmed again by a
  passing `flutter test` run.

Full detail: `docs/Sprint1_Report.md`.

---

## [Initial upgrade] — Production-Readiness Pass

The baseline pass that took the original prototype (see **Prototype**
below) and implemented fixes for every item `docs/CODE_REVIEW.md` flagged.
**Implemented without the Dart/Flutter SDK available** — see Sprint 1 above
for the verification this pass itself called for but couldn't perform.

### Added
- `lib/core/utils/copy_with.dart` — a `keep` sentinel + `resolve<T>()`
  helper so hand-written `copyWith` methods can clear nullable fields
  (`copyWith(x: null)`), fixing a bug where an applied promo code could
  never be removed.
- `lib/routing/auth_guard.dart` + `go_router_refresh_stream.dart` — a pure,
  unit-tested redirect guard bound to `AuthCubit`, replacing a router with
  no auth awareness at all.
- `lib/core/storage/onboarding_store.dart` — a persisted "has seen
  onboarding" flag; the splash screen now checks session + onboarding state
  instead of always routing to Onboarding.
- `lib/core/error/failure_mapper.dart` (`SupabaseFailureMapper`) and
  `lib/core/network/rpc_response.dart` (`RpcResponse`) — single sources of
  truth for exception→`Failure` mapping and Edge Function envelope parsing,
  replacing per-repository/datasource duplication.
- `lib/di/modules/` — DI split into 8 per-feature registration modules.
- `lib/core/localization/` (`AppLocalizations`, `LocaleCubit`,
  `LocaleStore`) — codegen-free EN/AR localization with persisted locale
  and automatic RTL for Arabic.
- `lib/design_system/theme/` (`AppColorsTheme`, `AppTheme`) — colors
  promoted to a `ThemeExtension`, dark-mode-ready, alongside the existing
  typography extension.
- Tests for the router guard, `copyWith` sentinel, failure mapper, RPC
  parser, and localization.

### Changed
- `pubspec.yaml` — removed `dio`, `connectivity_plus`, `json_annotation`
  (imported nowhere); added `flutter_localizations`, `shared_preferences`.
- `analysis_options.yaml` — enabled `strict-casts`, `strict-inference`,
  `strict-raw-types`, and a curated lint set.
- The Create Order Review step's price breakdown now shows a skeleton
  until server-authoritative pricing loads, instead of rendering from
  stale client-side defaults that disagreed with the backend.

Full detail: `docs/ARCHITECTURE_REPORT.md`, `docs/TECH_DEBT.md` (as they
stood at the time — since revised, see Sprints 1–5 above).

---

## [Prototype] — Initial Build

- Phase 1–4: Supabase backend (schema, RLS, Edge Functions), Clean
  Architecture + feature-first client, full customer-facing UI (auth,
  onboarding, home, create order, orders, addresses, notifications,
  profile) built against the Figma design system.
- Reviewed in `docs/CODE_REVIEW.md` — the review that motivated every
  change from **Initial upgrade** onward.
