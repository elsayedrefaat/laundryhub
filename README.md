<div align="center">

<img src="assets/icon/app_icon.png" width="96" height="96" alt="Cleanzy app icon" />

# Cleanzy

**A production-grade Flutter laundry pickup & delivery platform**
Clean Architecture · BLoC · Supabase · Cross-platform

[![CI](https://github.com/elsayedrefaat/cleanzy/actions/workflows/flutter-ci.yml/badge.svg)](https://github.com/elsayedrefaat/cleanzy/actions/workflows/flutter-ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.12-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Supabase](https://img.shields.io/badge/Backend-Supabase-3ECF8E?logo=supabase&logoColor=white)](https://supabase.com)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20%2B%20Feature--First-blue)](ARCHITECTURE.md)
[![State management](https://img.shields.io/badge/State-BLoC%2FCubit-6E4A9E?logo=bloc&logoColor=white)](https://bloclibrary.dev)
[![Platforms](https://img.shields.io/badge/Platforms-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Windows-informational)](TECH_STACK.md)
[![Tests](https://img.shields.io/badge/Tests-131%20passing-brightgreen)](TESTING.md)
[![Analyzer](https://img.shields.io/badge/flutter%20analyze-0%20issues-brightgreen)](analysis_options.yaml)
[![Docs](https://img.shields.io/badge/Docs-12%20guides-informational)](#documentation-map)
[![License](https://img.shields.io/badge/License-Proprietary-lightgrey.svg)](LICENSE)

[Overview](#overview) · [Why Cleanzy](#why-cleanzy) · [Preview](#application-preview) · [Architecture](#architecture) · [Features](#features) · [Tech Stack](#technology-stack) · [Getting Started](#installation) · [Docs](#documentation-map)

</div>

---

> [!NOTE]
> **This is the public, portfolio-published version** of a private project, published by its
> author, Elsayed Refaat, for technical evaluation. It is the real
> application — the same Clean Architecture, BLoC state management, Supabase
> backend, and 131-test suite that exist in the private source — with a
> security/hygiene pass applied before publishing. See [`NOTICE.md`](NOTICE.md)
> and [`SECURITY.md`](SECURITY.md) for exactly what that pass covered. Every
> claim in this README (test counts, analyzer results, screenshots) is
> verified against the actual codebase, not aspirational.

## Overview

**Cleanzy** is a production-oriented Flutter application for an on-demand
laundry pickup and delivery service. A customer schedules a pickup, chooses a
service and bag size, applies a promo code, and tracks the order through to
delivery — on top of a **server-authoritative Supabase** backend (Postgres +
Auth + Storage + Realtime + Edge Functions).

The engineering goal wasn't "make a laundry app" — it was **make the boring
parts of a real SaaS product boring in the right way**: predictable state
management, a domain layer that doesn't know Flutter exists, pricing/promo
logic the client is never trusted to compute itself, and a documentation
trail that lets a stranger (or a future version of the author) pick the
project back up without archaeology.

| | |
|---|---|
| **Type** | Customer-facing mobile/web app (Flutter) + serverless backend (Supabase) |
| **Status** | Feature-complete MVP, actively documented — see [`ROADMAP.md`](ROADMAP.md) |
| **Codebase** | 192 `lib/` source files · 28 test files · 131 tests · 0 analyzer issues *(verified — see [Testing](#testing))* |
| **Platforms** | Android, iOS, Web, Windows, Linux, macOS (single codebase) |
| **Audience of this repo** | Recruiters, engineering managers, product managers, and senior Flutter engineers evaluating real, working code |

---

## Why Cleanzy

Most portfolio apps optimize for looking finished. Cleanzy optimizes for
looking like it was **built the way a real product team would build it**:
server-authoritative business logic, an honest and current
[technical-debt inventory](docs/TECH_DEBT.md) instead of a hidden one, five
sprint reports each verified against a real `flutter analyze`/`flutter test`
run, and architecture decisions written down with their trade-offs
([`ENGINEERING_DECISIONS.md`](ENGINEERING_DECISIONS.md)) instead of just
their outcomes.

The full story of *why* it's built this way — business framing, product
decisions, and the trade-offs behind them — is its own section:
**[Why I Built Cleanzy](#why-i-built-cleanzy)**.

---

## Application Preview

> [!IMPORTANT]
> Every screenshot below is the **real, running application** — no mockups,
> no AI-generated imagery. `home.png` was re-captured on a real device after
> fixing a genuine layout bug found in an earlier Home capture (a
> `RenderFlex` overflow on the Active Order card — see
> [`docs/screenshots/README.md`](docs/screenshots/README.md) for the
> before/after and the fix itself).

<table>
<tr>
<td align="center" width="33%"><img src="docs/screenshots/splash.jpg" width="220" alt="Splash" /><br/><sub>Splash</sub></td>
<td align="center" width="33%"><img src="docs/screenshots/onboarding.jpg" width="220" alt="Onboarding" /><br/><sub>Onboarding</sub></td>
<td align="center" width="33%"><img src="docs/screenshots/login.jpg" width="220" alt="Login" /><br/><sub>Login</sub></td>
</tr>
<tr>
<td align="center" width="33%"><img src="docs/screenshots/home.png" width="220" alt="Home" /><br/><sub>Home</sub></td>
<td align="center" width="33%"><img src="docs/screenshots/select-service.jpg" width="220" alt="Create Order — Select Service" /><br/><sub>Create Order — Select Service</sub></td>
<td align="center" width="33%"><img src="docs/screenshots/create-order-bag-items.jpg" width="220" alt="Create Order — Bag & Items" /><br/><sub>Create Order — Bag & Items</sub></td>
</tr>
<tr>
<td align="center" width="33%"><img src="docs/screenshots/create-order-schedule.jpg" width="220" alt="Create Order — Schedule" /><br/><sub>Create Order — Schedule</sub></td>
<td align="center" width="33%"><img src="docs/screenshots/create-order-review.jpg" width="220" alt="Create Order — Review" /><br/><sub>Create Order — Review</sub></td>
<td align="center" width="33%"><img src="docs/screenshots/order-placed.jpg" width="220" alt="Order Placed" /><br/><sub>Order Placed</sub></td>
</tr>
<tr>
<td align="center" width="33%"><img src="docs/screenshots/tracking.jpg" width="220" alt="Order Tracking" /><br/><sub>Order Tracking</sub></td>
<td align="center" width="33%"><img src="docs/screenshots/profile.jpg" width="220" alt="Profile" /><br/><sub>Profile</sub></td>
<td align="center" width="33%"><img src="docs/screenshots/notifications.png" width="220" alt="Notifications" /><br/><sub>Notifications</sub></td>
</tr>
</table>

Every screen from the original request list is now captured, real, and
verified — the only intentional gap is `dashboard.png`, because this app
has no admin/analytics Dashboard screen (see the [FAQ](#faq)). A few nice-to-have extras
(Sign Up, a dedicated Settings sub-screen, responsive/loading/empty/error
states, and the demo GIF) are still open — see
[`docs/screenshots/README.md`](docs/screenshots/README.md) for exact status.

---

## Architecture

Clean Architecture in **feature-first** vertical slices. Every feature under
`lib/features/<name>/` is layered `data → domain → presentation`; the domain
layer is framework-free, and use cases return `Either<Failure, T>` (fpdart),
so the UI pattern-matches a typed result instead of wrapping calls in
`try/catch`.

```
UI (pages/widgets)
   │  BlocProvider (per-route factories; app-scoped Auth/Locale)
Cubit  ──uses──▶  UseCase  ──uses──▶  Repository (abstract)
                                          │
                          Supabase*Repository  with SupabaseFailureMapper
                                          │
                                     Datasource (PostgREST + Edge Functions)
                                          │
                                   Supabase (RLS, RPCs, Storage, Realtime)
```

| Concern | Implementation |
|---|---|
| Routing | `go_router`, with a pure, unit-tested `redirect` guard bound to `AuthCubit` via a `refreshListenable` |
| Dependency injection | `get_it`, one module per feature under `lib/di/modules/` |
| Error handling | One shared `SupabaseFailureMapper` mixin — `Failure.message` is always safe to show a user |
| Edge Functions | One `RpcResponse` parser for the `{success, data, error}` envelope every function returns |
| Design system | Tokens as Flutter `ThemeExtension`s — `context.colors.primary`, `AppTypography.of(context)` |
| Localization | Hand-rolled, codegen-free `AppLocalizations` + persisted `LocaleCubit` — English/Arabic, full RTL |
| Authorization | `customer`/`employee`/`admin`/`super_admin`, enforced in Postgres RLS and mirrored into the JWT |

**Full write-up:** [`ARCHITECTURE.md`](ARCHITECTURE.md) (layering, DI, routing, backend design, rationale) and [`docs/Architecture_Diagrams.md`](docs/Architecture_Diagrams.md) (Mermaid diagrams per subsystem).

### Clean Architecture, in practice

The dependency rule is enforced by convention, not just intention: `domain`
never imports `data` or `presentation`. A repository interface lives in
`domain/repositories/`; its Supabase-backed implementation lives in
`data/repositories/`; a Cubit in `presentation/cubit/` only ever sees the
interface, wired up by `get_it`. This means the domain and its tests never
import `flutter` or `supabase_flutter` at all.

### BLoC / Cubit

State management uses `flutter_bloc`'s **Cubit** — a restricted `Bloc` with
one `emit()`-driven state class per feature area, rather than event-mapped
`Bloc` classes. Every Cubit's state sequence (`Loading → Loaded`/`Error`) is
tested with `bloc_test`'s declarative `build`/`act`/`expect` API. Create
Order's four steps deliberately **share one Cubit** (via a nested
`ShellRoute`) so the in-progress draft survives step navigation; every other
feature gets a Cubit scoped to its own route.

### Dependency Injection

`get_it` is organized as one module per feature (`lib/di/modules/`) rather
than a single flat registration file — `lib/di/injection_container.dart` is
a thin composition root that calls each module's `register()`. Repositories
and use cases are lazy singletons; Cubits are factories (fresh per screen).

---

## Features

- **Auth** — Supabase email/password + guest (anonymous) sign-in, forgot
  password, and session-aware routing (a `go_router` guard reacts to
  sign-in/sign-out/token-expiry in real time).
- **Onboarding** — shown once (persisted); returning/signed-in users skip it.
- **Home** — greeting, active-order tracking card, quick reorder, pickup
  location, promo banner.
- **Create Order (4 steps)** — service → bag & special items → schedule →
  review. Delivery is always ≥ pickup + 1 day; promos validate
  **server-side**; the price breakdown shows a skeleton until authoritative
  pricing loads — never a stale total.
- **Orders** — active tracking timeline + history with receipts and ratings.
- **Addresses** — saved addresses with a single default (atomic switch).
- **Notifications** — per-user list with deep-link targets.
- **Profile & Settings** — edit profile, security toggles, and
  **English/Arabic with full RTL + Cairo type scale**.

Full feature-by-feature detail: [`FEATURES.md`](FEATURES.md).

---

## Technology Stack

| Layer | Choice | Why |
|---|---|---|
| Language / SDK | Dart 3 (`^3.12.2`), Flutter 3.44 | One codebase across mobile, web, and desktop |
| State | `flutter_bloc` (Cubit) + `equatable` | Small, explicit state surface with a first-class testing story |
| Navigation | `go_router` (`StatefulShellRoute` bottom-nav shell) | Declarative routing, first-class auth-aware `redirect` |
| DI | `get_it` | Simple service locator, split into per-feature modules |
| Backend | `supabase_flutter` | Auth, Postgres + RLS, Storage, Realtime, Edge Functions — one vendor, no separate HTTP client needed |
| Functional errors | `fpdart` (`Either<Failure, T>`) | Failures are typed values, never thrown exceptions the UI can forget to catch |
| Localization | `flutter_localizations` + hand-rolled `AppLocalizations` | Full English/Arabic + RTL without an ARB/codegen step |
| Local storage | `shared_preferences` | Small persisted flags (onboarding-seen, locale) |
| Icons / fonts | `flutter_svg`; Nunito (LTR) + Cairo (RTL) variable fonts | One file per family, works fully offline |
| Testing | `flutter_test`, `bloc_test`, `mocktail` | Unit tests for use cases/repositories, `bloc_test` for Cubits |
| Env config | `flutter_dotenv` | `.env` loaded at startup; the only reader is `lib/core/config/env.dart` |

Full detail and the alternatives considered for each: [`TECH_STACK.md`](TECH_STACK.md).

---

## Folder Structure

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
docs/screenshots/  real application screenshots + capture status
.github/           issue/PR templates, CI workflow
```

---

## Supabase Integration

Postgres is where business rules that must never be spoofed by a client
actually live:

- **Migrations** (`supabase/migrations/`) — schema, enums, **Row Level
  Security on every table**, triggers, and SQL RPCs for server-authoritative
  pricing, order lifecycle, and promo validation.
- **Edge Functions** (`supabase/functions/`) — eight thin, auth-forwarding
  wrappers over the RPCs (`create_order`, `validate_promo`,
  `update_order_status`, `assign_employee`, `complete_order`,
  `submit_order_rating`, `send_notification`, `update_app_settings`). They
  run with the caller's own JWT — RLS still applies, never a service-role
  bypass.
- **Storage** — `avatars` (private), `banners` + `service-icons` (public
  read); the database stores bucket-relative **paths**, not URLs.
- **Auth** — email/password + anonymous sessions; role
  (`customer`/`employee`/`admin`/`super_admin`) mirrored into the JWT's
  `app_metadata`.

---

## Responsive Design

The app is phone-first, with Splash/Auth/Onboarding already using
clamp-scaling instead of fixed pixel dimensions so they adapt across screen
widths. Web, Windows, Linux, and macOS build and run from the same
codebase today; extending the same responsive treatment to every screen
(and a deliberate breakpoint system for tablet/desktop widths) is an open,
tracked item — see [`ROADMAP.md`](ROADMAP.md) item 3, not a silent gap.

---

## Testing

**28 test files, 131 tests, 0 failures, 0 analyzer issues** — verified in
this repository (see [Getting Started](#running-locally) to reproduce). Tests
mirror `lib/`'s structure 1:1: use-case tests mock the repository interface,
Cubit tests use `bloc_test`'s state-sequence assertions, and the routing
guard is tested as a pure function independent of `go_router` itself.
`SupabaseCreateOrderRepository` also has the project's first
**repository-layer** test suite (mapping, cache behavior, promo validation).

Known, honestly-tracked gaps: six of seven repositories have no
repository-level tests yet, there are no datasource-level tests, and no
golden or end-to-end tests exist yet. Full breakdown: [`TESTING.md`](TESTING.md).

```bash
flutter test        # 131 tests
flutter analyze      # 0 issues
dart format .        # no diffs
```

---

## Performance

- **`buildWhen` isolation** on all 9 `BlocBuilder` call sites in Create
  Order — each rebuilds only on the exact state fields it renders.
- **Bounded, TTL-based caching** (5 minutes) for the four admin-managed
  catalog/pricing reads, deliberately never caching a *failed* fetch.
- **Variable fonts, not per-weight files** — one asset per family instead
  of 4–8 static files.
- Every controller/subscription/timer in the codebase was audited for a
  matching `dispose()`/`close()` — no leaks found.
- **Known limitation:** order/notification history uses a hard `limit: 50`
  with no cursor yet — tracked in [`ROADMAP.md`](ROADMAP.md).

---

## Accessibility

48dp minimum touch targets are verified on `OnboardingNextButton` and
`AppButton`'s `tinted` variant; screen-reader-facing strings on Auth are
localized, not just present. A systematic `Semantics`/label sweep, a real
WCAG contrast check on the status-badge palette, and focus-traversal audits
on multi-field forms are still needed across Home/Orders/Profile/Create
Order — stated plainly here and tracked in [`ROADMAP.md`](ROADMAP.md), not
glossed over.

---

## Installation

**Prerequisites:** Flutter (stable channel, SDK `^3.12.2`), a Supabase
project (the free tier works) — you'll use **your own** project, not the
author's.

```bash
git clone https://github.com/elsayedrefaat/cleanzy.git
cd cleanzy
flutter pub get
```

## Configuration

```bash
cp .env.EXAMPLE .env      # then fill in the values below
```

`.env` (loaded at startup, bundled as an asset):
```
SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co
SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY
```
The anon/publishable key is designed to be public; **never** put a
non-public secret in `.env`. Values are read only through
`lib/core/config/env.dart`, which fails loudly at startup if a key is
missing. See [`SECURITY.md`](SECURITY.md) for the full reasoning.

```bash
supabase db reset            # applies migrations/ then seed.sql
supabase functions deploy    # deploys the Edge Functions
```

Enable **Anonymous sign-ins** in your Supabase project's Auth settings to
let guest sign-in work — there's no OAuth provider configured yet, so the
social sign-in buttons start a guest session today rather than real OAuth.

## Running Locally

```bash
flutter run                  # any connected device/emulator
flutter run -d chrome        # Flutter Web
flutter build apk --release  # release Android build
```

Release builds only merge `android/app/src/main/AndroidManifest.xml`; the
debug-only manifest grants extra permissions the release build won't have
unless also declared in the main manifest. Sanity-check a release build on
a real device.

---

## Engineering Decisions

Notable trade-offs and the reasoning behind them — server-authoritative
pricing over client-computed totals, `Either<Failure, T>` over exceptions,
feature-first modules over a global layered `lib/data`, why
`CreateOrderRepository` got test coverage first, and the deliberate,
revisitable choice to stay codegen-free (no Freezed, no `gen_l10n`) for now.
Full list: [`ENGINEERING_DECISIONS.md`](ENGINEERING_DECISIONS.md).

---

## Why I Built Cleanzy

### The business problem

On-demand laundry is a genuinely awkward product problem: the customer's
entire experience of quality happens *outside* the app (did the shirt come
back clean, on time, undamaged), while everything the app controls is
logistics and trust — scheduling, pricing transparency, and knowing where
your order is right now. That reframes the product question from "build a
laundry app" to "build the thinnest, most trustworthy logistics and pricing
layer possible," which is why Cleanzy's engineering center of gravity is the
**order lifecycle and server-authoritative pricing**, not screen count.

### Product discovery

This was built as a solo engineering project without a funded discovery
process, a PM, or a research team — worth stating plainly rather than
implying otherwise. The product decisions below are the author's own
product reasoning, informed by how on-demand service apps in this space
generally work, not a synthesis of real user interviews.

### User research — assumptions, stated as such

Where the app encodes a belief about what a user needs, it's listed here as
an **assumption**, the same discipline the project's own backend-design docs
use (see `docs/backend/01_PROJECT_ANALYSIS.md`'s "labelled Assumption, not
invented business logic" convention):

- **Assumption:** customers care more about *knowing* their order's status
  than about granular delivery-time precision — hence an order-tracking
  timeline rather than a live map/ETA.
- **Assumption:** most customers have one primary address; a full
  multi-address, distinct-pickup-vs-delivery flow is lower priority than
  getting the core create-order flow right first (tracked honestly as a gap
  in [`ROADMAP.md`](ROADMAP.md) item 4, not hidden).
- **Assumption:** trust is won by making pricing feel authoritative, not
  fast — hence a loading skeleton over an optimistic (possibly wrong)
  number in Create Order's review step.

### UX thinking & information architecture

The navigation is a three-tab shell (Home / Orders / Profile) plus two
scoped flows that intentionally break out of it: Create Order (a focused,
4-step, back-button-safe wizard with its own shared Cubit so a draft
survives step navigation) and Addresses (a simple list + add/edit pair).
Everything else — order detail, edit profile, language, security, help,
notifications — is a detail route reached from one of the three tabs, never
a peer of them. That's a deliberate flattening: a user is always at most
two taps from Home.

### Design system

Colors, typography, spacing, radius, and shadows are extracted from Figma
as tokens (`docs/design-system/`) and delivered as Flutter `ThemeExtension`s,
so a widget reads `context.colors.primary` instead of a hex literal. Two
type scales — Nunito for LTR, Cairo for RTL — are wired through the same
`AppTypography` API, so switching to Arabic isn't a separate code path, just
a different token resolution.

### From design to Flutter

The font strategy is a concrete example of a design-fidelity decision that
became an engineering one: the first implementation used the `google_fonts`
package for fast iteration, then was deliberately migrated to bundled
variable fonts once "must work fully offline" became a hard requirement —
without changing `AppTypography`'s public API, so no call site outside that
one file had to change. See [ADR-001](docs/architecture/ADR-001-font-strategy.md).

### Backend decisions

Supabase was chosen over a custom backend for exactly one reason: it lets
Postgres — not a hand-rolled API server — own **Row Level Security**, RPCs,
and Edge Functions in one place, so "the client can't be trusted with X" has
a single, auditable enforcement point per rule instead of being scattered
across API handlers. `docs/backend/06_SUPABASE_ARCHITECTURE.md` documents
the concrete schema design that came out of that decision.

### Architecture decisions

Clean Architecture and feature-first modules were chosen so that a reviewer
(or a future contributor) can understand one feature end-to-end without
holding the whole app in their head — see [Architecture](#architecture)
above and the full rationale in [`ARCHITECTURE.md`](ARCHITECTURE.md).

### Engineering trade-offs

Every deliberate corner cut is written down with its reasoning rather than
discovered by a reviewer — codegen-free `copyWith` over Freezed, one
repository given full test coverage before the others (risk-based, not
alphabetical), deferred strict lints that would touch nearly all 192
`lib/` files for no behavioral gain. Full list:
[`ENGINEERING_DECISIONS.md`](ENGINEERING_DECISIONS.md).

### AI-assisted development

Modern AI-assisted tooling was part of this project's workflow — the
project's own local dev scripts reference an AI-native IDE
(`fix_emu.ps1`'s comments mention keeping the Android emulator's graphics
path working "for Trae's and Android Studio's" launches), and the
sprint-by-sprint methodology in `docs/` (a claim isn't "done" until it's
verified against a real `flutter analyze`/`flutter test` run) reflects a
workflow built around fast AI-assisted iteration paired with an explicit,
human-owned verification discipline. Architecture decisions, trade-offs,
and what actually shipped were reviewed and owned by the author, not
delegated wholesale.

### Lessons learned

- **Server-authoritative design pays for itself in UX simplicity.** Once
  pricing/status live only in Postgres, the client's job reduces to "show a
  skeleton until the RPC answers" — no reconciliation logic for "what if
  the optimistic value was wrong."
- **A shared failure-mapping mixin was worth writing before the second
  repository existed**, not after the fifth one reinvented error handling.
- **Codegen-free choices are a real, revisitable trade-off**, not a free
  lunch — tracked explicitly in `docs/TECH_DEBT.md` rather than forgotten.
- **Writing down what's *not* done is as valuable as writing down what
  is.** `docs/TECH_DEBT.md` is rewritten each release rather than
  accumulated — an item disappearing from it means it was verified fixed,
  not quietly dropped. That discipline is what makes this README's metrics
  trustworthy rather than aspirational.

### Future SaaS vision

The architecture is deliberately positioned for a second surface without a
rewrite: the role model (`customer`/`employee`/`admin`/`super_admin`)
already exists in Postgres RLS and the JWT — an operator/admin dashboard for
managing orders, employees, and pricing is the natural next surface once
there's a real need for one, built on the same repositories and RPCs the
customer app already uses (see [Future Vision](#roadmap) below).

---

## Roadmap

Near-term: full localization/accessibility/responsiveness breadth, Supabase
Realtime for live order tracking, cursor-based pagination, and
distinct pickup/delivery addresses. Medium-term: client-side role
awareness (the backend already supports it), broader repository/datasource
test coverage, and a Freezed migration. Full, currently-accurate list:
[`ROADMAP.md`](ROADMAP.md).

---

## Contributing

See [`CONTRIBUTING.md`](CONTRIBUTING.md) for the local workflow, quality
gates, and how to propose a change. Questions and architecture discussions
are welcome in [GitHub Discussions](../../discussions).

## License

Proprietary, all rights reserved — see [`LICENSE`](LICENSE) and
[`NOTICE.md`](NOTICE.md) for what that means for viewing, running, and
contributing to this code.

## FAQ

**Is this a real, working app, or a portfolio mockup?**
Real. Clean Architecture, BLoC, a Supabase backend with RLS-enforced
business logic, and a 131-test suite all exist and are verified — see
[Testing](#testing).

**Can I run it myself?**
Yes — see [Installation](#installation). You'll need your own Supabase
project; this repo intentionally ships no working credentials.

**Why isn't it fully open source?**
It's published for evaluation, not reuse — see [`NOTICE.md`](NOTICE.md).
Issues and PRs are still welcome; see [`CONTRIBUTING.md`](CONTRIBUTING.md).

**Why isn't Home in the screenshot gallery?**
It was captured with a real, since-fixed layout bug (see
[Application Preview](#application-preview)) and hasn't been re-captured
yet. Screens aren't shown with known visual bugs, and nothing here is
faked. See [`docs/screenshots/README.md`](docs/screenshots/README.md) for
full capture status.

**Is there an admin/employee dashboard?**
Not yet — the backend's role model supports one, but no admin-facing UI has
been built. See [Future SaaS Vision](#why-i-built-cleanzy).

## Contact

Built and maintained by **Elsayed Refaat**. Open an issue for bugs/features,
a [Discussion](../../discussions) for anything else, or reach out via the
GitHub profile linked on this repository.

---

## Documentation Map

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
| [`docs/screenshots/README.md`](docs/screenshots/README.md) | Real screenshot status and how to complete the set |
| [`docs/Architecture_Diagrams.md`](docs/Architecture_Diagrams.md) | Mermaid diagrams for every subsystem |
| [`docs/Portfolio_Review.md`](docs/Portfolio_Review.md) | An independent-style self-review — scores, strengths, gaps |
| [`docs/`](docs) | Deep technical reference: backend design, admin/RBAC specs, ADRs, sprint-by-sprint history, Figma design-system tokens |
