# LaundryHub (Cleanzy) — Laundry Pickup & Delivery

[![Flutter](https://img.shields.io/badge/Flutter-Dart%203-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Architecture](https://img.shields.io/badge/architecture-Clean%20%2B%20feature--first-blue)](ARCHITECTURE.md)
[![State management](https://img.shields.io/badge/state-BLoC%2FCubit-6E4A9E)](https://bloclibrary.dev)
[![Backend](https://img.shields.io/badge/backend-Supabase-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com)
[![Tests](https://img.shields.io/badge/tests-131%20passing-brightgreen)](TESTING.md)
[![Analyzer](https://img.shields.io/badge/flutter%20analyze-0%20issues-brightgreen)](analysis_options.yaml)
[![License](https://img.shields.io/badge/license-proprietary-lightgrey.svg)](LICENSE)

> **Portfolio note.** This is the public portfolio edition of a private
> project, published by its author for technical evaluation. It's the real
> application — Clean Architecture, BLoC, Supabase backend, and test suite
> intact — with a security/hygiene pass applied before publishing. See
> [`NOTICE.md`](NOTICE.md) and [`SECURITY.md`](SECURITY.md) for details.

## Overview

**Cleanzy** is a production-oriented Flutter app for an on-demand laundry
service: customers schedule a pickup, choose a service and bag, apply
promos, and track their order through delivery — on top of a
**server-authoritative Supabase** backend (Postgres + Auth + Storage +
Realtime + Edge Functions).

Clean Architecture, feature-first modules, BLoC/Cubit, `get_it`, and a
token-based design system. Everything the client shouldn't be trusted with
— pricing, promo validation, order-status transitions — runs server-side
in Postgres, never in the app.

---

## Features

- **Auth** — Supabase email/password + guest (anonymous) sign-in, forgot
  password; **session-aware routing** (redirects, logout, token-expiry
  handling) driven by a `go_router` guard bound to `AuthCubit`.
- **Onboarding** — shown once (persisted); returning/signed-in users skip it.
- **Home** — greeting, active-order tracking card, quick reorder, pickup
  location, promo banner.
- **Create Order (4 steps)** — service → bag & special items → schedule →
  review. Delivery is always ≥ pickup + 1 day. Promos validate
  server-side; the price breakdown shows a **skeleton until authoritative
  pricing loads** (never a stale total).
- **Orders** — active tracking timeline + history with receipts and ratings.
- **Addresses** — saved addresses with a single default (atomic switch).
- **Notifications** — per-user list with deep-link targets.
- **Profile & Settings** — edit profile, security toggles, and
  **language: English / Arabic with full RTL + Cairo type scale**.

Full feature-by-feature detail: [`FEATURES.md`](FEATURES.md).

---

## Screenshots

_Screenshots are not included in this portfolio edition yet — the fastest
way to see the app is to run it locally (see [Getting started](#getting-started)
below). If you're reviewing this repo as a hiring panel and would like a
walkthrough video or a build to try, reach out to the author._

<!--
Suggested layout once screenshots are added:
| Onboarding | Home | Create Order | Order Tracking |
|---|---|---|---|
| ![](docs/screenshots/onboarding.png) | ![](docs/screenshots/home.png) | ![](docs/screenshots/create_order.png) | ![](docs/screenshots/orders.png) |
-->

---

## Architecture

Clean Architecture + **feature-first** vertical slices. Each feature is
layered `data → domain → presentation`; the domain is framework-free and
use cases return `Either<Failure, T>` (fpdart), so the UI switches on a
typed result rather than try/catch.

```
UI (pages/widgets)
   │  BlocProvider (per-route factories; app-scoped Auth/Locale/Home)
Cubit  ──uses──▶  UseCase  ──uses──▶  Repository (abstract)
                                          │
                          Supabase*Repository  with SupabaseFailureMapper
                                          │
                                     Datasource (PostgREST + Edge Functions)
                                          │
                                   Supabase (RLS, RPCs, Storage, Realtime)
```

**Why Clean Architecture here:** the domain layer (entities, use cases,
repository interfaces) never imports Flutter or Supabase — it's plain
Dart, trivially unit-testable, and the backend could be swapped without
touching a single Cubit. Each `lib/features/<name>/` owns its full stack
rather than the app having one global `data/`/`domain/`/`presentation/`,
so a feature is a unit you can read and reason about on its own.

**Why BLoC/Cubit here:** Cubit gives a small, explicit surface — one
`emit()`-driven state class per feature area — with a first-class testing
story (`bloc_test`'s `build`/`act`/`expect`), which matched this app's
state shapes better than a larger state-management framework would.

Full write-up, including routing, DI, error handling, and role model:
[`ARCHITECTURE.md`](ARCHITECTURE.md). Diagram-heavy deep dive (Mermaid,
per subsystem): [`docs/Architecture_Diagrams.md`](docs/Architecture_Diagrams.md).

---

## Folder structure

```
lib/
  core/            config, error (+ failure_mapper), network (rpc_response),
                   storage (onboarding), localization, supabase, utils (copy_with)
  design_system/   colors, typography, spacing, radius, shadows, icons,
                   theme (app_theme, app_colors_theme), widgets
  di/              injection_container.dart + modules/*
  routing/         app_router.dart, auth_guard.dart, go_router_refresh_stream.dart
  features/<name>/ data/ (datasources, models, repositories)
                   domain/ (entities, repositories, usecases)
                   presentation/ (cubit, pages, widgets)
supabase/          migrations/, functions/ (Edge Functions), seed.sql
test/              mirrors lib/ (usecases, cubits, routing, core helpers)
docs/              architecture, backend, design-system, admin, reports
```

---

## Tech stack

| Area | Choice |
|---|---|
| Language / SDK | Dart 3 (`^3.12.2`), Flutter |
| State | `flutter_bloc` (Cubit) + `equatable` |
| Navigation | `go_router` (incl. `StatefulShellRoute` bottom-nav shell) |
| DI | `get_it` |
| Backend | `supabase_flutter` (Auth, Postgres/RLS, Storage, Realtime, Edge Functions) |
| Functional errors | `fpdart` (`Either`) |
| Localization | `flutter_localizations` + hand-rolled `AppLocalizations` |
| Local storage | `shared_preferences` |
| Icons / fonts | `flutter_svg`; Nunito (LTR) + Cairo (RTL) variable fonts |
| Testing | `flutter_test`, `bloc_test`, `mocktail` |
| Env | `flutter_dotenv` |

Full stack detail and rationale (why each choice, what was considered
instead): [`TECH_STACK.md`](TECH_STACK.md).

---

## Supabase integration

Postgres is where business rules that must never be spoofed by a client
actually live — not just a data store behind a REST API:

- **Migrations** (`supabase/migrations/`) — schema, enums, **RLS on every
  table**, triggers, and SQL RPCs for server-authoritative pricing, order
  lifecycle, and promo validation.
- **Edge Functions** (`supabase/functions/`) — eight thin, auth-forwarding
  wrappers over the RPCs: `create_order`, `validate_promo`,
  `update_order_status`, `assign_employee`, `complete_order`,
  `submit_order_rating`, `send_notification`, `update_app_settings`. They
  run with the caller's own JWT, so RLS still applies — never a
  service-role bypass.
- **Storage** — `avatars` (private), `banners` + `service-icons` (public
  read); the database stores bucket-relative **paths**, not URLs.
- **Auth** — email/password + anonymous (guest) sessions; role
  (`customer`/`employee`/`admin`/`super_admin`) is mirrored into the JWT's
  `app_metadata` and read back by Postgres helper functions
  (`is_admin()`, `is_staff()`, etc.).

---

## Getting started

**Prerequisites:** Flutter (stable), Dart SDK `^3.12.2`, a Supabase project
(free tier works) — you'll use **your own** project, not the original
author's.

```bash
flutter pub get
cp .env.EXAMPLE .env      # then fill in the values below
flutter run
```

Quality gates:
```bash
flutter analyze
flutter test
dart format .
```

### Environment setup
`.env` (loaded at startup, bundled as an asset):
```
SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY
```
The anon/publishable key is designed to be public; **never** put a
non-public secret in `.env`. Values are read only through
`lib/core/config/env.dart`, which fails loudly if a key is missing. See
[`SECURITY.md`](SECURITY.md) for the full reasoning.

### Supabase setup
```bash
supabase db reset            # applies migrations/ then seed.sql
supabase functions deploy    # deploys the Edge Functions
```

To let the Login/Sign Up social buttons work, enable **Anonymous
sign-ins** in your own Supabase project's Auth settings — they start a
guest session today rather than real OAuth, since no OAuth provider is
configured yet.

### Building a release APK
```bash
flutter build apk --release
```
Release builds only merge `android/app/src/main/AndroidManifest.xml`; the
debug-only manifest grants extra permissions (like `INTERNET`) a release
build won't have unless they're also declared in the main manifest.
Sanity-check a release build on a real device.

---

## Testing

**28 test files**, ~131 tests, covering use cases, Cubits (`bloc_test`),
the routing guard as a pure function, error mapping, localization
completeness (`en`/`ar` parity is enforced by a failing test if a key is
missing a translation), and the first repository-layer test suite
(`SupabaseCreateOrderRepository`). Full breakdown, tooling, and known
coverage gaps: [`TESTING.md`](TESTING.md).

```bash
flutter test
flutter analyze
```

---

## Performance considerations

- **`buildWhen` isolation** on every `BlocBuilder` in the Create Order flow
  (9 call sites across 4 steps) — each builder rebuilds only on the exact
  state fields it renders, instead of on every state change.
- **Bounded, TTL-based caching** for the four admin-managed catalog/pricing
  reads (services, bags, special items, pricing settings) — a 5-minute
  in-memory cache in `SupabaseCreateOrderRepository`, deliberately never
  caching a *failed* fetch so a transient error can't lock in permanently.
- **Variable fonts, not per-weight font files** — one file per family
  covers the whole weight/slant range instead of 4–8 static files, keeping
  both binary size and the font declaration small (see
  [ADR-001](docs/architecture/ADR-001-font-strategy.md)).
- Every `TextEditingController`/`PageController`/`StreamSubscription`/`Timer`
  in the codebase was audited for a matching `dispose()`/`close()` — no
  leaks found (Sprint 4 memory audit).
- **Known limitation:** order/notification history uses a hard `limit: 50`
  with no cursor yet — see [`ROADMAP.md`](ROADMAP.md).

---

## Accessibility

- 48dp minimum touch targets verified on `OnboardingNextButton` and
  `AppButton`'s `tinted` variant, without a visible size change.
- Screen-reader-facing tooltip/`semanticLabel` strings on Auth are
  localized, not just present in one language.
- **Known gap, tracked honestly:** a systematic `Semantics`/label sweep,
  real WCAG contrast verification on the status-badge palette, text-scaling
  checks, and focus-traversal audits on multi-field forms are still needed
  across Home/Orders/Profile/Create Order — see
  [`ROADMAP.md`](ROADMAP.md) and [`docs/TECH_DEBT.md`](docs/TECH_DEBT.md).
  This is called out deliberately rather than glossed over: accessibility
  work here is real but partial, by screen, not app-wide yet.

---

## Roadmap

Localization/accessibility/responsiveness breadth, Supabase Realtime for
live order tracking, cursor-based pagination, client-side role-awareness,
and a Freezed migration are the highest-priority open items. Full,
currently-accurate list: [`ROADMAP.md`](ROADMAP.md).

---

## Lessons learned

A few things worth calling out from building this, beyond "it works":

- **Server-authoritative design pays for itself immediately in UX
  clarity.** Once pricing/status live only in Postgres, the client's job
  simplifies to "show a skeleton until the RPC answers" — there's no
  reconciliation logic for "what if the optimistic value was wrong."
- **A shared failure-mapping mixin was worth writing early.** Adding
  `SupabaseFailureMapper` once, before every repository existed, meant
  every subsequent repository got user-safe error messages for free
  instead of each one reinventing error translation.
- **Codegen-free choices (localization, `copyWith`) are a real trade-off,
  not a free lunch.** They kept the build simple, but the cost — losing
  compile-time exhaustiveness/type-safety in exchange — is explicit and
  tracked in [`docs/TECH_DEBT.md`](docs/TECH_DEBT.md) rather than
  forgotten. Revisiting them (Freezed, `gen_l10n`) is a known, deliberate
  future step, not a surprise waiting to be discovered.
- **Testing the highest-risk layer first beats testing breadth-first.**
  Only one of seven repositories has full test coverage
  (`CreateOrderRepository`) — but it's the one with pricing and promo
  logic, chosen deliberately over an arbitrary alphabetical pass. See
  [`ENGINEERING_DECISIONS.md`](ENGINEERING_DECISIONS.md).
- **Writing down what's *not* done is as valuable as writing down what
  is.** `docs/TECH_DEBT.md` is rewritten each release rather than
  accumulated — if an item disappears from it, it's because it was
  verified fixed, not quietly dropped. That discipline is what makes this
  README's claims (test counts, analyzer status) trustworthy rather than
  aspirational.

---

## Documentation map

| Doc | What's in it |
|---|---|
| [`ARCHITECTURE.md`](ARCHITECTURE.md) | Layering, DI, routing, error handling, backend design, rationale |
| [`FEATURES.md`](FEATURES.md) | Feature-by-feature functional detail |
| [`TECH_STACK.md`](TECH_STACK.md) | Every dependency and why it was chosen (or not) |
| [`TESTING.md`](TESTING.md) | Test philosophy, coverage, tooling, known gaps |
| [`ROADMAP.md`](ROADMAP.md) | Current, honest "what's next" |
| [`SECURITY.md`](SECURITY.md) | Security posture + this repo's publication hygiene |
| [`ENGINEERING_DECISIONS.md`](ENGINEERING_DECISIONS.md) | Notable trade-offs, explained |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Local workflow, quality gates, guidelines |
| [`CHANGELOG.md`](CHANGELOG.md) | Chronological change history |
| [`NOTICE.md`](NOTICE.md) | Provenance, license, third-party attributions |
| [`docs/Architecture_Diagrams.md`](docs/Architecture_Diagrams.md) | Mermaid diagrams for every subsystem |
| [`docs/Portfolio_Review.md`](docs/Portfolio_Review.md) | An independent engineering review — scores, strengths, gaps |
| [`docs/`](docs) | Deep technical reference: backend design, admin/RBAC specs, ADRs, sprint-by-sprint history, Figma design-system tokens |

---

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md) for the local workflow, quality
gates, and how to propose a change.

## License

Proprietary, all rights reserved — see [`LICENSE`](LICENSE) and
[`NOTICE.md`](NOTICE.md).
