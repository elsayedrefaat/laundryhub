# Architecture

Cleanzy (LaundryHub) is built with **Clean Architecture** in **feature-first**
vertical slices, on top of a **server-authoritative Supabase** backend.
Nothing the client computes — price, promo validity, order status — is
trusted; the Flutter app renders state and calls RPCs, Postgres decides.

## Layering

Every feature under `lib/features/<name>/` is split into three layers:

```
presentation/   Widgets + Cubit (flutter_bloc). Owns UI state, emits from
                use-case results, never talks to Supabase directly.
   │  calls
domain/         Framework-free: entities, abstract Repository interfaces,
                UseCases. A UseCase returns Either<Failure, T> (fpdart) —
                the caller pattern-matches, no try/catch at the UI layer.
   │  implemented by
data/           datasources (PostgREST / Edge Function calls), models
                (JSON <-> entity mapping), and the concrete
                Supabase*Repository, which maps exceptions to Failures via
                the shared SupabaseFailureMapper mixin.
```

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

The dependency rule is strict: `domain` never imports `data` or
`presentation`; `presentation` never imports a concrete `data` class, only
the `domain` abstractions wired up by DI.

## Cross-cutting concerns

| Concern | How it's handled |
|---|---|
| **Routing** | `go_router`, built as a factory with a pure, tested `redirect` guard (`lib/routing/auth_guard.dart`) bound to `AuthCubit` via a `refreshListenable` (`GoRouterRefreshStream`), so auth state changes re-evaluate the current route automatically. |
| **Dependency injection** | `get_it`, registered in per-feature modules under `lib/di/modules/`; `lib/di/injection_container.dart` is a thin composition root that just calls each module's `register()`. |
| **Error handling** | One `SupabaseFailureMapper` mixin, reused by every repository, so a `PostgrestException`/`AuthException`/network error always becomes a typed `Failure` whose `message` is guaranteed user-safe to render directly. |
| **Edge Functions** | A single `RpcResponse` parser handles the `{success, data, error}` envelope every Edge Function returns, so response parsing isn't duplicated per call site. |
| **Design system** | Tokens (`AppColors`, `AppTypography`, `AppSpacing`, `AppRadius`, `AppShadows`) delivered as Flutter `ThemeExtension`s, so a widget reads `context.colors.primary` / `AppTypography.of(context)` and the same code adapts across locale (Cairo for Arabic) and theme. |
| **Localization** | A hand-rolled, codegen-free `AppLocalizations` + a persisted `LocaleCubit`. Switching to Arabic flips the whole app to RTL and the Cairo variable font. |
| **Authorization / roles** | `customer` / `employee` / `admin` / `super_admin`, modeled in Postgres (RLS policies + helper functions `is_admin()`, `is_staff()`, `is_super_admin()`, `is_service_role()`) and mirrored into the Supabase JWT's `app_metadata`. The client currently has no role-awareness of its own — see [`ROADMAP.md`](ROADMAP.md). |

## Backend: Postgres as the source of truth

The Supabase project (`supabase/`) is not just a data store — it's where the
business rules that must never be spoofed by a client actually live:

- **`supabase/migrations/`** — schema, enums, **Row Level Security on every
  table**, triggers, and SQL RPCs for order pricing, lifecycle transitions,
  and promo validation. Five migrations, applied in order:
  `init_schema` → `auth_security` → `business_logic` → two follow-up fixes
  (`validate_promo` envelope shape, a `set_default_address` RPC).
- **`supabase/functions/`** — eight Edge Functions
  (`create_order`, `validate_promo`, `update_order_status`,
  `assign_employee`, `complete_order`, `submit_order_rating`,
  `send_notification`, `update_app_settings`) that are thin, auth-forwarding
  wrappers over the SQL RPCs — they run with the *caller's* JWT, not a
  service-role bypass, so Postgres RLS still applies to every request.
- **`supabase/seed.sql`** — deterministic sample data for local development.

See [`docs/backend/`](docs/backend/) for the original schema/architecture
design docs and [`docs/architecture/`](docs/architecture/) for ADRs (font
strategy, launcher-icon generation).

## Why this shape

- **Either over exceptions at the UI boundary** — a Cubit that calls a
  UseCase gets a typed `Left(Failure)` / `Right(value)`, not an exception it
  might forget to catch. Failures are data, not control flow.
- **Feature-first, not layer-first** — `lib/features/orders/` contains its
  own `data`/`domain`/`presentation`, instead of one global `lib/data/`,
  `lib/domain/` per the whole app. A feature can be understood, tested, and
  (in principle) deleted as a unit.
- **Server-authoritative pricing and status** — the client never computes a
  final price or decides an order's next valid status; it always asks
  Postgres via an RPC and renders a loading skeleton until the authoritative
  value arrives, rather than showing an optimistic number that could be
  wrong.

For a deeper, diagram-heavy walkthrough of every subsystem (DI graph, routing
guard, Create Order's 4-step flow, auth flow, state management, theming,
localization, and testing strategy), see
[`docs/Architecture_Diagrams.md`](docs/Architecture_Diagrams.md) — it
predates this file and goes further with Mermaid diagrams per subsystem.
