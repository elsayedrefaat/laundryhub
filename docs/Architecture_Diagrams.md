# Architecture Diagrams

The current, comprehensive architecture reference for Cleanzy — every
diagram below reflects the codebase as it stands after five sprints of
verified work (see `CHANGELOG.md` and `docs/Sprint1_Report.md` –
`docs/Sprint4_Report.md`). Where a diagram names a file, that file exists
and was read directly to draw it — nothing here is aspirational.

## Contents
1. [System Architecture](#1-system-architecture)
2. [Clean Architecture Layers](#2-clean-architecture-layers)
3. [Feature-First Structure](#3-feature-first-structure)
4. [Dependency Injection](#4-dependency-injection)
5. [Routing](#5-routing)
6. [Authentication Flow](#6-authentication-flow)
7. [Create Order Flow](#7-create-order-flow)
8. [Supabase Architecture](#8-supabase-architecture)
9. [State Management](#9-state-management)
10. [Error Handling](#10-error-handling)
11. [Theme System](#11-theme-system)
12. [Localization](#12-localization)
13. [Testing Strategy](#13-testing-strategy)

---

## 1. System Architecture

```mermaid
flowchart TB
    subgraph Client["Flutter Client (Android · iOS · Web · Desktop)"]
        UI["Pages & Widgets"]
        State["Cubits (flutter_bloc)"]
        Domain["Domain (entities, use cases)"]
        Data["Repositories & Datasources"]
        UI --> State --> Domain --> Data
    end

    subgraph Supabase["Supabase Backend"]
        Auth["Auth (GoTrue)\nemail/password + anonymous"]
        DB[("Postgres\nRLS on every table")]
        Storage["Storage\navatars (private) · banners/service-icons (public)"]
        Edge["Edge Functions\ncreate_order · validate_promo · ..."]
        RPC["SQL RPCs\nserver-authoritative pricing/order logic"]
        Edge --> RPC --> DB
    end

    Data -->|"PostgREST (RLS-scoped reads)"| DB
    Data -->|"supabase_flutter"| Auth
    Data -->|"supabase_flutter"| Storage
    Data -->|"functions.invoke()"| Edge
```

**Why this shape.** The client is never trusted with money or authorization
— pricing, promo validation, and order-status transitions all run in
`security definer` SQL RPCs behind Edge Functions (`supabase/migrations/`,
`supabase/functions/`). Row-Level Security is the real authorization
boundary; the client-side auth guard (§5) is defense-in-depth on top of it,
not a replacement for it.

---

## 2. Clean Architecture Layers

```mermaid
flowchart TB
    Widget["Widget / Page\n(StatelessWidget / StatefulWidget)"]
    Cubit["Cubit\n(flutter_bloc)"]
    UseCase["UseCase\n(single-purpose, one `call()`)"]
    RepoIface["Repository — abstract interface\n(domain layer, framework-free)"]
    RepoImpl["Supabase*Repository\n`with SupabaseFailureMapper`"]
    Datasource["Datasource\n(PostgREST / Edge Function calls)"]
    Supabase[("Supabase")]

    Widget -->|"context.read<Cubit>()"| Cubit
    Cubit -->|"await useCase(params)"| UseCase
    UseCase -->|"depends on interface, not impl"| RepoIface
    RepoIface -.->|"registered in DI as"| RepoImpl
    RepoImpl -->|"guard(() => datasource.x())"| Datasource
    Datasource --> Supabase

    RepoImpl -->|"Either<Failure, T>"| UseCase
    UseCase -->|"Either<Failure, T>"| Cubit
    Cubit -->|"emit(state)"| Widget
```

**The domain layer never imports Flutter or Supabase.** `ServiceOption`,
`AuthUser`, `TrackedOrder`, and every other entity under `domain/entities/`
is a plain Dart class. Use cases return `Either<Failure, T>` (via `fpdart`)
instead of throwing, so a Cubit always gets a typed result to `switch`/
`match` on — there is no scattered `try/catch` in the presentation layer.

**Example, traced end to end** (`GetServiceOptions`):
```
SelectServicePage.initState()
  → context.read<CreateOrderCubit>().loadServiceOptions()
    → _getServiceOptions(const NoParams())              // UseCase
      → CreateOrderRepository.getServiceOptions()       // abstract
        → SupabaseCreateOrderRepository.getServiceOptions()
          → guard(() => _serviceOptionsCache.get(_datasource.getServiceOptions))
            → SupabaseCreateOrderDatasource.getServiceOptions()
              → _client.from('services').select(...).eq('is_active', true)
```

---

## 3. Feature-First Structure

```mermaid
flowchart LR
    subgraph Feature["lib/features/&lt;name&gt;/"]
        direction TB
        D["data/\ndatasources · models · repositories"]
        Dom["domain/\nentities · repositories (interface) · usecases"]
        P["presentation/\ncubit · pages · widgets"]
        D --> Dom
        P --> Dom
    end

    Auth["auth"]:::f
    Home["home"]:::f
    Orders["orders"]:::f
    Addr["addresses"]:::f
    CO["create_order"]:::f
    Prof["profile"]:::f
    Notif["notifications"]:::f
    Onb["onboarding"]:::f
    Splash["splash"]:::f

    classDef f fill:#e9efff,stroke:#2b8cee

    Home -.->|reads via interface| Prof
    Home -.->|reads via interface| Addr
    CO -.->|reads via interface| Addr
```

Nine features, each a vertical slice with the same internal shape. Every
cross-feature dependency goes through the **repository interface**, never a
concrete class — `SupabaseHomeRepository` depends on `ProfileRepository`
and `AddressesRepository` (the abstractions), so Home never imports
Profile's or Addresses' Supabase-specific internals. This is why the two
dotted-arrow dependencies above are the *only* two in the whole app: Home
needs the signed-in user's name (Profile) and default address (Addresses)
to build its greeting card, and Create Order needs the default address to
submit an order.

---

## 4. Dependency Injection

```mermaid
flowchart TB
    Main["main()"] --> Configure["di.configureDependencies()"]
    Configure --> Core["registerCoreModule\n(SupabaseClient)"]
    Core --> AuthM["registerAuthModule"]
    AuthM --> ProfileM["registerProfileModule"]
    ProfileM --> AddrM["registerAddressesModule"]
    AddrM --> HomeM["registerHomeModule\n(needs Profile + Addresses)"]
    HomeM --> OrdersM["registerOrdersModule"]
    OrdersM --> COM["registerCreateOrderModule\n(needs Addresses)"]
    COM --> NotifM["registerNotificationsModule"]

    Main -.->|"registered directly\n(needs SharedPreferences, awaited first)"| Onboarding["OnboardingStore"]
    Main -.-> LocaleS["LocaleStore"]
```

`lib/di/injection_container.dart` is a thin orchestrator — it only calls
`registerXModule(getIt)` for each of the 8 feature modules, in the order
above. `get_it`'s lazy singletons don't strictly require registration in
dependency order (nothing is *constructed* until first resolved), but the
order documents intent and prevents anyone from accidentally assuming a
different one. `OnboardingStore`/`LocaleStore` are the two exceptions —
registered directly in `main()`, after `SharedPreferences.getInstance()` is
awaited, because the router and splash screen need to read them
synchronously before the widget tree exists.

---

## 5. Routing

```mermaid
stateDiagram-v2
    [*] --> Splash
    Splash --> Onboarding: unauthenticated,\nnever seen onboarding
    Splash --> Login: unauthenticated,\nonboarding seen
    Splash --> Home: authenticated

    Onboarding --> Login: finished/skipped\n(markSeen persisted)

    Login --> Home: sign-in succeeds
    Login --> SignUp
    SignUp --> Home: sign-up succeeds\n(session created)

    Home --> Login: sign-out /\ntoken-expiry (redirect fires)

    state Home {
        [*] --> HomeTab
        HomeTab --> OrdersTab
        OrdersTab --> ProfileTab
        ProfileTab --> HomeTab
    }
```

`lib/routing/auth_guard.dart`'s `resolveAuthRedirect()` is a **pure
function** — no `BuildContext`, no I/O — called from `GoRouter`'s
`redirect` on every navigation. `lib/routing/go_router_refresh_stream.dart`
adapts `AuthCubit.stream` into a `Listenable` so sign-in, sign-out, and a
background token-refresh failure all re-run the guard automatically, without
any screen having to navigate on auth-state-change itself. This is why
`test/routing/auth_guard_test.dart` can test every redirect rule without
spinning up a widget tree at all.

---

## 6. Authentication Flow

```mermaid
sequenceDiagram
    participant U as User
    participant LP as LoginPage
    participant AC as AuthCubit
    participant AR as AuthRepository
    participant SB as Supabase Auth

    U->>LP: submits email + password
    LP->>AC: login(email, password)
    AC->>AR: call Login usecase
    AR->>SB: signInWithPassword()
    SB-->>AR: session + user (or AuthException)
    AR-->>AC: Either<Failure, AuthUser>
    AC->>AC: emit(AuthAuthenticated(user))
    AC-->>LP: Right(user)
    LP->>LP: context.go(AppRoutes.home)
    Note over AC: GoRouterRefreshStream also fires,\nre-running resolveAuthRedirect independently —\nthe explicit navigate and the guard agree.
```

Guest sign-in (`loginAsGuest()`) follows the identical path via
`_auth.signInAnonymously()` — same `AuthUser`, same `AuthAuthenticated`
state, same RLS policies (`to authenticated` covers anonymous sessions
too), just no email/password. `AuthCubit`'s constructor also subscribes to
`authStateChanges()` independently of any explicit `login()` call, so a
session restored by `Supabase.initialize()` at cold start, or a token
refresh failure mid-session, both flow through the same
`AuthAuthenticated`/`AuthUnauthenticated` states the router guard reacts to.

---

## 7. Create Order Flow

```mermaid
flowchart LR
    subgraph Shell["ShellRoute — one CreateOrderCubit for all 4 steps"]
        S1["1. Select Service"]
        S2["2. Bag & Items"]
        S3["3. Schedule"]
        S4["4. Review"]
        S1 --> S2 --> S3 --> S4
    end

    S4 -->|"submitOrder()"| RPC["create_order Edge Function\n(server computes price, writes order)"]
    RPC -->|"TrackedOrder"| Dialog["OrderConfirmationDialog"]
    Dialog -->|"Track Order"| OrdersTab
    Dialog -->|"Back to Home"| HomeTab["HomeCubit.load()\n(explicitly refreshed —\nsingleton, won't reload on its own)"]
```

One `CreateOrderCubit` instance (a DI *factory*, so a fresh one per flow
entry) is provided once, above the `ShellRoute`, and survives navigation
between all four steps — this is why the draft (selected service, bag,
items, schedule, promo) doesn't reset when the user goes back a step. Each
page's `BlocBuilder`s use a `buildWhen` scoped to the exact `CreateOrderState`
fields they render (Sprint 4), so, for example, adjusting a special item's
quantity on step 2 no longer rebuilds the bag-tile list above it.
`CreateOrderState.pricingStatus` gates the Review step's price breakdown —
it renders a skeleton, never a total computed from placeholder defaults,
until the server's real `shipping_fee`/`tax_rate` have loaded.

---

## 8. Supabase Architecture

```mermaid
erDiagram
    profiles ||--o{ addresses : owns
    profiles ||--o{ orders : places
    profiles ||--o{ notifications : receives
    profiles ||--o{ device_tokens : registers
    orders ||--o{ order_items : contains
    orders ||--o{ order_status_events : logs
    orders ||--o| order_ratings : rated_by
    orders }o--|| addresses : "pickup / delivery"
    services ||--o{ order_items : "service line"
    bag_options ||--o{ order_items : "bag line"
    special_items ||--o{ order_items : "special-item line"
```

`profiles.role` (`customer` / `employee` / `admin` / `super_admin`) is
enforced by RLS policies on every table and mirrored into the JWT's
`app_metadata.role` claim (`handle_new_user()` / `sync_role_to_auth()`
triggers), so a Postgres function can check the caller's role without a
table read (no RLS recursion risk). Money-affecting writes — order
creation, promo validation, status transitions — go through `security
definer` SQL RPCs invoked via Edge Functions, never a direct client
`insert`/`update` on `orders`. See `supabase/migrations/` for the full
schema and `supabase/functions/` for the eight Edge Functions.

---

## 9. State Management

```mermaid
flowchart TB
    subgraph Cubit["Cubit&lt;State&gt;"]
        Method["method(params)"] --> Emit1["emit(Loading)"]
        Emit1 --> Await["await useCase(params)"]
        Await --> Match{"result.match(...)"}
        Match -->|Left| EmitErr["emit(Error(failure.message))"]
        Match -->|Right| EmitOk["emit(Loaded(data))"]
    end

    Widget["BlocBuilder&lt;Cubit, State&gt;"] -->|"buildWhen: scoped to\nthe fields this widget renders"| Rebuild["rebuild only on relevant change"]
    EmitErr --> Widget
    EmitOk --> Widget
```

Every data-backed Cubit (`Auth`, `Home`, `Orders`, `Profile`, `Addresses`,
`Notifications`, `CreateOrder`) follows the identical
`Initial → Loading → Loaded | Error` lifecycle — confirmed by direct
reading of all seven in Sprint 4, not by convention alone. Cubit lifetime
is deliberate, not uniform: `AuthCubit`/`HomeCubit` are app-scoped
singletons (session and the Home tab's `StatefulShellRoute.indexedStack`
both need to survive tab switches); `CreateOrderCubit` is a factory scoped
to one flow entry; the rest are per-route factories. `CreateOrderState` —
the one state large enough for it to matter — is where `buildWhen`
isolation was added (§7, Sprint 4); the other six states are simple enough
(one `BlocBuilder` per page) that isolating further wouldn't be measurable.

---

## 10. Error Handling

```mermaid
flowchart LR
    Action["Repository action\n(await datasource.x())"] --> Try{exception?}
    Try -->|FunctionException| F1["Left(UnexpectedFailure(\nedge function's own {error:{message}}))"]
    Try -->|AuthException| F2["Left(UnexpectedFailure(e.message))"]
    Try -->|PostgrestException| F3["Left(UnexpectedFailure(e.message))"]
    Try -->|FormatException\n(bad RPC envelope)| F4["Left(UnexpectedFailure(generic))"]
    Try -->|anything else| F5["Left(UnexpectedFailure(generic))"]
    Try -->|none| Ok["Right(value)"]

    F1 & F2 & F3 & F4 & F5 --> UI["Presentation layer renders\nFailure.message directly — guaranteed user-safe"]
    Ok --> UI
```

One mixin, `SupabaseFailureMapper` (`lib/core/error/failure_mapper.dart`),
implements this exactly once; all 7 Supabase-backed repositories do
`with SupabaseFailureMapper` and wrap their body in `guard(() async {...})`.
No repository has its own `try`/`catch`. The Edge Function envelope
(`{success, data, error}`) and the direct-RPC envelope (`{ok, data, error}`)
are each unwrapped by exactly one shared helper,
`lib/core/network/rpc_response.dart`'s `RpcResponse` — no datasource
hand-parses either shape.

---

## 11. Theme System

```mermaid
flowchart TB
    AppTheme["AppTheme.light({locale})"] --> Typo["AppTypography.forLocale(locale)\n(Cairo for 'ar', Nunito otherwise)"]
    AppTheme --> Colors["AppColorsTheme.light()"]
    Typo & Colors -->|"ThemeData.extensions"| ThemeData
    ThemeData -->|"MaterialApp.router(theme:)"| App

    Widget1["Widget"] -->|"AppTypography.of(context)"| Typo
    Widget2["Widget"] -->|"context.colors.primary"| Colors
    Widget3["Legacy widget"] -->|"AppColors.primary\n(static, still works)"| Static["AppColors\n(source of truth for values)"]
    Colors -.->|"sourced from"| Static
```

Colors are additive — `AppColorsTheme` is a `ThemeExtension` mirroring the
same values `AppColors`' static constants hold, so every pre-existing
`AppColors.x` reference keeps compiling unchanged, while new/refactored
widgets can read `context.colors.x` and get a dark-theme-ready path for
free the day `AppColorsTheme.dark()` is added. Typography has always gone
through the extension; it's genuinely locale-aware today (Arabic renders
in Cairo, English in Nunito) via `AppTheme.light(locale:)`.

---

## 12. Localization

```mermaid
flowchart LR
    Store["LocaleStore\n(SharedPreferences)"] --> Cubit["LocaleCubit\n(app-scoped)"]
    Cubit -->|"BlocBuilder<LocaleCubit, Locale>"| MaterialApp
    MaterialApp -->|"locale + supportedLocales +\nlocalizationsDelegates"| RTL["Directionality\n(automatic RTL for 'ar')"]

    Widget["Widget"] -->|"context.l10n.t('key')"| L10n["AppLocalizations"]
    L10n -->|"lookup 'ar'/'en' map,\nfallback to 'en', then to the key"| Value["localized string"]
    L10n -->|"t(key, params: {...})"| Sub["{placeholder} substitution"]
```

`AppLocalizations` is a hand-rolled, codegen-free catalog (no
`gen_l10n`/ARB step) — a deliberate trade-off matching `copyWith`'s (§10 of
`docs/TECH_DEBT.md`): zero `build_runner`, at the cost of no
compile-time-checked keys. Selecting Arabic on the Language screen calls
`LocaleCubit.setLanguage('ar')`, which persists via `LocaleStore` and emits
a new `Locale` — `MaterialApp` rebuilds immediately (no restart) with RTL
layout and the Cairo type scale. A dedicated test
(`test/core/localization/app_localizations_test.dart`) asserts every
English key has a distinct, non-empty Arabic value, so an untranslated key
fails the build instead of silently falling back to English text in the
Arabic app.

---

## 13. Testing Strategy

```mermaid
flowchart TB
    subgraph Pyramid[" "]
        direction TB
        Widget["Widget tests\ntest/widget_test.dart, app_button_test.dart\n(auth-gated routing, first-launch/returning-user flows)"]
        Cubit["Cubit tests (bloc_test)\nevery data-backed Cubit's Loading/Loaded/Error path"]
        UseCase["Use-case tests\ndelegate-to-repository + failure-propagation, per feature"]
        Repo["Repository tests (new, Sprint 4)\nmock the datasource interface;\nassert mapping + guard() wiring + cache behavior"]
        Core["Core helper tests\ncopy_with · failure_mapper · rpc_response · app_localizations · auth_guard"]
    end
    Widget --- Cubit --- UseCase --- Repo --- Core
```

131 tests total. The heaviest coverage sits at the use-case/Cubit layer
(present for all seven data-backed features) and the pure `core/`/`routing`
helpers (each independently unit-tested with no widget tree needed).
Repository-layer testing is new this release — established for
`CreateOrderRepository` (mapping, the Sprint 4 cache's hit/miss/failure
behavior, promo-validation branches) as the pattern the other six
repositories should follow next. Datasource-layer tests (the raw
PostgREST/Edge Function call sites) and golden tests for design-system
widgets remain open — see `docs/TECH_DEBT.md §4`.
