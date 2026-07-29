# Architecture Report — Before vs After

> **This is a historical record of the initial production-readiness upgrade**
> (the pass this report originally documented, before any sprint had run a
> real `flutter analyze`/`flutter test`). For the **current, comprehensive**
> architecture reference — Mermaid diagrams for every subsystem, verified
> against the live codebase across five sprints — see
> **[`docs/Architecture_Diagrams.md`](Architecture_Diagrams.md)**. This
> document is kept for its "why" narrative; nothing below has been
> contradicted by later work, but §8 has been updated to reflect what
> Sprints 1–4 actually verified.

Scope of the upgrade: harden an already well-structured Flutter + Supabase app
to a production bar **without** rewriting the architecture. Clean Architecture,
feature-first slices, BLoC/Cubit, `get_it`, and the design system are all
retained. This report contrasts the state before and after.

---

## 1. High-level

| Dimension | Before | After |
|---|---|---|
| Architecture pattern | Clean Architecture + feature-first (sound) | **Unchanged** — preserved and reinforced |
| Auth ↔ routing | `AuthCubit` existed but router **ignored** it (no guard) | Router **factory** with `redirect` + `refreshListenable` bound to `AuthCubit` |
| First-run UX | Splash → Onboarding → Login **every launch** | Session/onboarding-aware; signed-in users go straight Home; onboarding once |
| Error handling | `_guard` try/catch **duplicated in 9 repos** | One `SupabaseFailureMapper` mixin |
| Edge Function parsing | `{success,data}` unwrap **duplicated** in datasources | One `RpcResponse` helper |
| DI | One 80-line `configureDependencies()` | 8 per-feature modules + thin orchestrator |
| `copyWith` | Nullable fields **could not be cleared** (latent bug) | Sentinel-guarded; `null` clears |
| Pricing display | Rendered from **stale client defaults** pre-load | Gated on `pricingStatus`; skeleton/Retry |
| Theming | Typography themed; **colors static & un-themed** | Colors also a `ThemeExtension` (dark-ready) |
| Localization | Infra defined but **never wired**; English-only in practice | Wired end-to-end; **Arabic works (RTL + Cairo)** |
| Dependencies | 3 unused (`dio`, `connectivity_plus`, `json_annotation`) | Removed; added only what's used |
| Static analysis | Bare `flutter_lints` | `strict-casts/inference/raw-types` + curated lints |
| Tests | 22 files (use cases + cubits) | + router guard, copyWith, failure mapper, RPC parser, l10n |

---

## 2. Routing & session — before/after

**Before**
```
final GoRouter appRouter = GoRouter(initialLocation: splash, routes: [...]);
// No redirect. No refreshListenable. Splash always -> Onboarding.
// Unauthenticated deep links render protected screens; RLS is the only gate.
```

**After**
```
GoRouter createAppRouter({required AuthCubit authCubit, required OnboardingStore onboarding}) =>
  GoRouter(
    initialLocation: splash,
    refreshListenable: GoRouterRefreshStream(authCubit.stream),   // re-gate on auth change
    redirect: (_, s) => resolveAuthRedirect(                       // pure, unit-tested
      location: s.matchedLocation,
      isAuthenticated: authCubit.state is AuthAuthenticated,
      hasSeenOnboarding: onboarding.hasSeenOnboarding,
    ),
    routes: [...],                                                 // unchanged
  );
```
Guard is a **pure function** (`resolveAuthRedirect`) → fully testable without a
widget tree. Sign-out / token-expiry now navigate the user to Login
automatically (defense-in-depth on top of RLS).

---

## 3. Data layer — before/after

**Before** — each of 9 repositories carried its own near-identical guard:
```dart
Future<Either<Failure,T>> _guard<T>(...) async {
  try { return await action(); }
  on FunctionException ... on AuthException ... on PostgrestException ... catch(_) ...
}
```
and datasources each re-checked `decoded['success'] == true && decoded['data'] is Map`.

**After** — single source of truth:
```dart
class SupabaseOrdersRepository with SupabaseFailureMapper implements OrdersRepository {
  Future<...> getOrders() => guard(() async { ... });   // shared
}
// datasource:
return RpcResponse.dataMap(response.data);               // shared
```
Error→message policy and envelope shape now change in **one** place.

---

## 4. Dependency Injection — before/after

**Before:** `injection_container.dart` = one function registering ~40 things.

**After:**
```
di/
  injection_container.dart      // configureDependencies() -> calls modules in order
  modules/
    core_module.dart            // SupabaseClient
    auth_module.dart  home_module.dart  orders_module.dart
    addresses_module.dart  create_order_module.dart
    profile_module.dart  notifications_module.dart
```
Each feature owns its registrations; the orchestrator documents dependency order
(Profile + Addresses before Home; Addresses before Create Order).

---

## 5. State modelling — the `copyWith` fix

**Before**
```dart
CreateOrderDraft copyWith({String? promoCode, ...}) =>
  CreateOrderDraft(promoCode: promoCode ?? this.promoCode, ...); // can't clear
```

**After** (codegen-free, backward compatible)
```dart
CreateOrderDraft copyWith({Object? promoCode = keep, ...}) =>
  CreateOrderDraft(promoCode: resolve<String?>(promoCode, this.promoCode), ...);
// copyWith()            keeps
// copyWith(promoCode:x) sets
// copyWith(promoCode:null) CLEARS  <-- new; enables removePromo()
```

---

## 6. Theming & localization — before/after

**Before:** `MaterialApp` hardcoded `AppTypography.english()`; colors referenced
as `AppColors.x` statics; `AppTypography.arabic()/forLocale()` defined but never
called; no `localizationsDelegates`/`supportedLocales`.

**After:** `AppTheme.light(locale:)` registers **both** typography and an
`AppColorsTheme` `ThemeExtension`; `MaterialApp` rebuilds on `LocaleCubit`
changes with delegates + `supportedLocales`; Arabic switches to **RTL + Cairo**
and is reachable from the Language screen. Colors-in-theme + a documented
`AppColorsTheme.dark()` slot make dark mode a localized change rather than a
project-wide edit.

---

## 7. What deliberately did NOT change
- Feature-first folder structure and the domain/data/presentation layering.
- Public repository/use-case/cubit contracts (swaps are internal).
- The design-system token **values** (`AppColors`, `AppTypography`, spacing,
  radius) — only their *delivery* (theme extension) was extended, additively.
- Server-authoritative pricing and the Supabase RLS/Edge-Function backend.

---

## 8. Residual architectural risk — resolved, then re-verified four more times

The "unverified build" risk this section originally flagged was resolved in
Sprint 1 (`docs/Sprint1_Report.md`): a working toolchain was located, and
every claim above was confirmed against a real `flutter analyze`/`flutter
test` run rather than by inspection. Sprints 2–4 then ran that same
verification again after every subsequent change — the repository has never
shipped a documented change without a clean analyzer and a green test suite
since. Current counts: **0 analyzer issues, 131 tests passing** (see
`docs/FINAL_SCORE.md` for the progression).

What genuinely remains (breadth, not risk — see `docs/TECH_DEBT.md` for the
current, complete inventory):
- Localization, accessibility, and responsiveness are wired and *working*
  end-to-end, but not yet applied to every screen (Home/Orders/Profile/
  Create Order still have hardcoded strings, fixed dimensions, and no
  systematic `Semantics` sweep — Sprint 3's scope was Auth/Onboarding/shared
  widgets).
- Repository/datasource test coverage exists for `CreateOrderRepository`
  (Sprint 4) but not yet the other six repositories.
- Supabase Realtime, cursor-based pagination, and the Freezed/`gen_l10n`
  codegen migration remain deliberately deferred, larger pieces of work.
