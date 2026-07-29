# Tech Stack

| Layer | Choice | Why |
|---|---|---|
| Language / SDK | Dart 3 (`^3.12.2`), Flutter | Single codebase across Android, iOS, web, Windows, Linux, macOS. |
| State management | `flutter_bloc` (Cubit) + `equatable` | Predictable, testable state transitions; `bloc_test` gives fast, deterministic Cubit tests without a widget tree. |
| Navigation | `go_router` (incl. `StatefulShellRoute` for the bottom-nav shell) | Declarative routing with a first-class `redirect` guard for auth-aware navigation. |
| Dependency injection | `get_it` | Simple service locator, split into per-feature modules (`lib/di/modules/`) instead of one giant registration file. |
| Backend | `supabase_flutter` (Auth, Postgres + RLS, Storage, Realtime, Edge Functions) | One vendor for auth, database, storage, and serverless functions; its client also covers networking/connectivity, so no separate HTTP or connectivity package is needed. |
| Functional error handling | `fpdart` (`Either<Failure, T>`) | Failures are typed return values, not thrown exceptions the UI might forget to catch. |
| Localization | `flutter_localizations` + a hand-rolled `AppLocalizations` | Full English/Arabic + RTL support without a `build_runner`/ARB codegen step. |
| Local storage | `shared_preferences` | Small persisted flags (onboarding-seen, locale) — no need for a full local database yet. |
| Icons / fonts | `flutter_svg`; Nunito (LTR) + Cairo (RTL) variable fonts | One variable-font file per family covers the whole weight (and, for Cairo, slant) range — see [ADR-001](docs/architecture/ADR-001-font-strategy.md). |
| Testing | `flutter_test`, `bloc_test`, `mocktail` | Unit tests for use cases/repositories, `bloc_test` for Cubits, `mocktail` for mocking repository/datasource boundaries. |
| Environment config | `flutter_dotenv` | `.env` loaded at startup and bundled as an asset; the only reader is `lib/core/config/env.dart`, which fails loudly (not silently) if a key is missing. |
| Linting | `flutter_lints` | Baseline analyzer rules, extended in `analysis_options.yaml` (e.g. `prefer_relative_imports`). |
| Icon generation | `flutter_launcher_icons` | Generates Android/iOS/web/Windows launcher icons from one source image — see [ADR-002](docs/architecture/ADR-002-app-icon-generation.md). |

## Backend detail (Supabase)

- **Postgres** — schema, enums, and **Row Level Security on every table**
  (see `supabase/migrations/`).
- **Auth** — email/password + anonymous (guest) sessions; role
  (`customer`/`employee`/`admin`/`super_admin`) mirrored into the JWT's
  `app_metadata` and read back by Postgres helper functions.
- **Edge Functions** (Deno/TypeScript, `supabase/functions/`) — thin,
  auth-forwarding wrappers over SQL RPCs: `create_order`, `validate_promo`,
  `update_order_status`, `assign_employee`, `complete_order`,
  `submit_order_rating`, `send_notification`, `update_app_settings`.
- **Storage** — `avatars` (private), `banners` + `service-icons` (public
  read); the database stores bucket-relative **paths**, never signed URLs,
  so URL generation stays server-controlled.
- **Realtime** — supported by the schema design (`orders`,
  `order_status_events`, `notifications`) but not yet wired into the client;
  see [`ROADMAP.md`](ROADMAP.md).

## Why not X?

- **No Redux/Provider/Riverpod** — Cubit (a restricted, single-method
  `Bloc`) was enough for this app's state shapes and keeps the mental model
  small; `flutter_bloc`'s testing story (`bloc_test`) was a deciding factor.
- **No Freezed/`build_runner`** — deliberately codegen-free today (a sentinel
  based `copyWith` in `lib/core/utils/copy_with.dart` instead), trading
  some compile-time type safety for a simpler build pipeline. Documented as
  an intentional, revisitable trade-off in
  [`docs/TECH_DEBT.md`](docs/TECH_DEBT.md), not an oversight.
- **No separate HTTP client** — `supabase_flutter`'s bundled realtime/HTTP
  client already covers every network need the app has.
