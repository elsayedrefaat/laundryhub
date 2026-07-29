# Cleanzy (laundry_app) — Principal Engineer Code Review

**Reviewer stance:** Principal Flutter Engineer + Product Architect. Pre-merge, production bar. No compliments for their own sake — every positive is load-bearing, every criticism is actionable and cites code.

**What I actually read:** `pubspec.yaml`, `analysis_options.yaml`, `main.dart`, DI container, `env.dart`, `supabase_client.dart`, full routing (`app_router.dart`, `app_routes.dart`), the `create_order` slice (cubit, draft, state), `auth_cubit`, orders datasource/repository/mapper, `splash_page`, design-system tokens + `status_badge`, the Supabase migrations/edge functions (from the prior architecture review), and the `test/` tree. This is a substantiated review, not a vibe.

**One-line verdict:** This is a **genuinely above-average portfolio codebase** — clean architecture applied correctly, a real server-authoritative Supabase backend, and unusually good code comments — held back by a handful of **real defects and half-wired systems** (no auth route guard, a `copyWith` null bug, unused dependencies, dead i18n infrastructure, duplicated error handling) that a senior reviewer will find in the first hour.

---

## TL;DR scorecard

| # | Area | Score /10 |
|---|---|---|
| 1 | Project Architecture | **8** |
| 2 | Code Quality | **7** |
| 3 | Flutter Best Practices | **7** |
| 4 | Design System | **7.5** |
| 5 | UX | **6.5** |
| 6 | Backend Readiness | **8** |
| 7 | Security | **7.5** |
| 8 | Performance | **7.5** |
| 9 | Portfolio Quality | **8** |
| | **Weighted overall** | **≈ 7.5** |

**Merge decision:** ❌ **Not as-is.** Fix the Critical list (§ "Critical issues") first — most are <1 day of work. After that, this is a clean merge and a strong portfolio piece.

---

## 1. Project Architecture — 8/10

**Strengths (brief, because they're real):**
- Textbook **Clean Architecture + feature-first**: every feature is a vertical slice (`data / domain / presentation`), domain is framework-free, use cases return `Either<Failure, T>` via `fpdart`. This is done *correctly*, not cargo-culted.
- **Cubit lifecycle is deliberate and well-reasoned**: per-route factories for most screens, a shared `CreateOrderCubit` scoped to a `ShellRoute` so the draft survives the 4-step flow, `AuthCubit`/`HomeCubit` as app-scoped singletons — and the DI comments *explain why* each choice was made. That is senior-level intent.
- DI is centralized and readable (`injection_container.dart`), interfaces registered against implementations (`registerLazySingleton<AuthRepository>(() => SupabaseAuthRepository(...))`).

**Problems:**
- **The global `appRouter` singleton is not integrated with auth state.** `app_router.dart` builds `final GoRouter appRouter = GoRouter(...)` with **no `redirect` and no `refreshListenable`** (confirmed by grep — zero occurrences). The app has a perfectly good app-scoped `AuthCubit` and the router simply ignores it. Consequences in §5/§7. Architecturally, routing and the single most important cross-cutting concern (session) are decoupled in the wrong direction.
- **Global mutable singletons** (`appRouter`, `getIt`) are conventional but make routing effectively untestable and un-injectable. No `test/` file touches the router — not a coincidence.
- **DI is one 80-line function.** Fine at 8 features; at 20 it becomes a merge-conflict magnet. Per-feature registration modules (`authModule(getIt)`, `ordersModule(getIt)`) would scale better. Minor now, flagged for scale.
- Dependency *management* has rot: **`dio` and `connectivity_plus` are declared in `pubspec.yaml` but imported nowhere in `lib/`** (grep: zero hits). `json_annotation` is declared with **no `build_runner`/`json_serializable`** in dev-deps and no `.g.dart` anywhere — it generates nothing. Three dependencies earning their keep as dead weight and audit noise.

---

## 2. Code Quality — 7/10

**Strengths:**
- **Naming and readability are excellent.** Intention-revealing names throughout; the "why" comments (e.g. the `_embeddedList` PostgREST one-to-one note, the `HomeCubit` singleton rationale) are better than most production code I review.
- Small, single-purpose use cases; consistent `Either` error surface with a documented "`Failure.message` is safe to show the user" contract.

**Problems (these are the ones that matter):**
- **`copyWith` null bug — latent, repeated, and a real defect.** In `CreateOrderDraft.copyWith` (and the same hand-written pattern elsewhere): `promoCode: promoCode ?? this.promoCode`. This makes it **impossible to clear a nullable field**. Once a promo is applied, there is no way to *remove* it via `copyWith` — passing `null` is indistinguishable from "don't change." Any "remove promo / deselect service" feature will silently no-op. This is the classic Dart `copyWith` trap and it's in the core order model. Use sentinel objects, `freezed`, or explicit `bool clearPromo` flags.
- **Duplicated exception-mapping across every repository.** `_guard()` in `SupabaseOrdersRepository` catches `FunctionException`/`AuthException`/`PostgrestException`/`catch(_)` and maps to `UnexpectedFailure` — and the comment literally says *"same pattern as the other Supabase repositories in this app."* That's an admission of copy-paste across ~7 repositories. Extract a `SupabaseFailureMapper` / mixin into `core/`. DRY + single point of change for error UX.
- **Duplicated Edge-Function envelope handling.** `if (decoded is! Map || decoded['success'] != true) throw FormatException(...)` appears in datasources ad hoc. The backend has a clean shared `callRpc` helper; the *client* has no equivalent — every datasource re-checks the `{success,data}` shape by hand. Add a `client-side invokeRpc<T>()` helper.
- **Manual JSON mapping everywhere** with unguarded `as` casts (`row['order_number'] as String`, `row['shipping_fee'] as num`). Readable, but fragile: a null or a type drift from the DB throws at runtime instead of failing typed/tested. With `json_annotation` already a (unused) dependency, either wire up codegen or drop the dep — right now you get the cost of neither.
- **Client pricing defaults are stale and duplicative.** `CreateOrderDraft` defaults `shipping = 10, taxRate = 0.08`, but the seed sets `shipping_fee = 30, tax_rate = 0.14`. The comment says the server recomputes (true), but the **estimate shown to the user before the settings fetch resolves is wrong by 3× shipping and ~2× tax.** Duplicated pricing logic (client estimate vs server truth) that has already drifted — exactly why the estimate should render only after `GetPricingSettings` resolves, or be removed.
- **Dead/aspirational infrastructure counts as code debt:** the bilingual `AppTypography.arabic()` / `forLocale()` (see §4) is defined and never called; the unused deps above. Dead code that *looks* live is worse than absent code.

---

## 3. Flutter Best Practices — 7/10

**Strengths:**
- Heavy, correct **`const` usage**; `StatelessWidget`s decomposed into small named widgets (`_LogoLockup`, etc.), which keeps rebuild scope tight.
- State management is idiomatic `flutter_bloc` with sealed states for simple screens and a single immutable state + status enums for the complex flow — appropriate tool per screen.
- Graceful nav-data fallback (`_MissingNavigationDataPage`) instead of force-unwrapping `state.extra` — a maturity signal.

**Problems:**
- **Localization is built but never wired.** `MaterialApp.router` registers only `AppTypography.english()` and has **no `localizationsDelegates`, `supportedLocales`, or `locale`** (grep confirmed). `AppTypography.arabic()`/`forLocale()` exist but are never invoked anywhere in `lib/`. So the "bilingual EN/AR, RTL-ready" story is **non-functional** — the app is English-only in practice. Either wire `flutter_localizations` + a `LocaleCubit` or stop advertising bilingual support.
- **Colors bypass the theme.** Typography is a proper `ThemeExtension`, but `AppColors` is a bag of `static const Color` used directly (`AppColors.primary`) across widgets. `ThemeData` only gets a `ColorScheme.fromSeed`. This is a **parallel, un-themed color system**: a dark theme is effectively impossible without touching every widget, and Material components won't match your palette. Promote colors into a `ThemeExtension` too, for parity with typography.
- **No responsiveness strategy.** Fixed pixel dimensions (`Image.asset(width: 86, height: 94)`, `fontSize: 40` hardcoded in `splash_page`). No `LayoutBuilder`/`MediaQuery`/breakpoints observed. Fine for one phone size; it will look wrong on tablets/foldables/web (all of which are build targets per `pubspec` platforms).
- Rebuild optimization is *adequate* but there's no visible use of `buildWhen`/`context.select` to scope rebuilds on the big `CreateOrderState`; every `emit` rebuilds all listeners of that cubit. Not a bug at this size, but the immutable-single-state choice makes selective rebuilds important as the review step grows.

---

## 4. Design System — 7.5/10

**Strengths:**
- A **real token system** with dedicated files (colors, typography, spacing, radius, shadows, icons) *and* markdown docs, extracted from Figma with traceability comments. Spacing is a clean 4pt scale; radius is sensible; typography is a well-structured `ThemeExtension` with a documented scale. This is better than most.
- Reusable primitives exist (`StatusBadge`, `EmptyState`, `ErrorState`, `LoadingState`, `AppButton`, `AppCard`, steppers) — the beginnings of a proper component library.

**Problems:**
- **Colors aren't in the theme** (see §3) — the biggest design-system inconsistency: two token delivery mechanisms (extension for type, statics for color).
- **Some tokens are explicitly unverified/speculative.** `StatusBadge`'s own comment: warning/info tones "remain anticipated… verify against Figma when a screen first needs them," and `AppStatusTone.warning` uses a *solid* fill while success/error use subtle tints — an internal inconsistency baked into the component. Shipping tokens you haven't validated is how design drift starts.
- **Two divergent status vocabularies.** The domain `OrderStatus { inTransit, delivered, cancelled }` (3 values) collapses the backend's 8-state `order_status` enum via `OrderMapper`. Reasonable for a customer timeline, but it's a **lossy model that diverges from backend truth** and will bite the moment the customer UI needs to distinguish `picked_up` from `out_for_delivery` (which the timeline already does via a *separate* representation — so you effectively have status modeled twice).
- No dark theme, no design-token tests (golden tests absent), and the 10px badge font is a one-off override outside the type scale (acknowledged in a comment, but still a scale leak).

---

## 5. UX — 6.5/10

**Strengths:**
- Loading / empty / error states are **first-class** (dedicated widgets, used consistently), and the missing-nav-data page is a thoughtful degrade path.
- Schedule flow enforces the "delivery ≥ pickup + 1 day" rule *in the cubit* with auto-advancing delivery — good, forgiving UX.

**Problems:**
- **No auth-gated routing.** Because the router has no `redirect`, an unauthenticated deep link to `/` renders Home against a null user (repositories return "You are not signed in." failures) instead of bouncing to Login; and a signed-in returning user still sits through **Splash → Onboarding → Login every launch** (`splash_page` hardcodes `context.go(onboarding)` with no session check, no "onboarding seen" flag). This is the single most visible UX/security gap.
- **Onboarding shows on every launch** — no persisted "seen" flag (acknowledged in `01_PROJECT_ANALYSIS.md`, still unfixed).
- **One address for both pickup and delivery.** `CreateOrderCubit.submitOrder` uses the default saved address for *both* `pickupAddressId` and `deliveryAddressId`, and there's no address-picker step. If a user has no saved address, order placement hard-fails late in the flow ("Add a saved address before placing an order.") rather than being caught up front. Real conversion killer.
- **Accessibility is minimal.** No `Semantics`, no explicit focus handling, small 10px badge text, color-only status cues in places. For a portfolio targeting product-design managers, a11y is a visible miss.
- **i18n non-functional** (§3) — an Arabic-speaking user gets English + LTR despite the infrastructure.

---

## 6. Backend Readiness — 8/10

**Strengths (this is the strongest area):**
- **Server-authoritative everything.** Pricing, promo validation, order creation, and status transitions live in `security definer` SQL RPCs behind Edge Functions; the client explicitly treats its own totals as a throwaway estimate. This is exactly right and rare in portfolio apps.
- **Repository + datasource split is clean and honest**: datasources speak raw `Map<String,dynamic>`/PostgREST, repositories map to domain entities and centralize error handling, RLS is the real authorization boundary. N+1 is deliberately avoided via embedded selects (`order_items(...)`, `order_status_events(...)`), and history reads are bounded (`limit`).
- Auth is now a **real** Supabase integration (session restored in `Supabase.initialize`, `authStateChanges()` stream wired into `AuthCubit`, guest login) — a big step up from the "auth is a UI stub" state the older docs describe.

**Problems:**
- **Zero offline readiness** despite `connectivity_plus` being a dependency — it's never used, there's no cache, no queue, no optimistic persistence. "Offline-ready" is currently aspirational. Either implement (drift/hive cache + connectivity gating) or drop the dep and the claim.
- **Client/server pricing drift** (§2) — the stale `10 / 0.08` defaults undermine the otherwise-clean server-authoritative story for the pre-fetch window.
- **No realtime on the client yet** — the backend arch doc designs realtime on `orders`/`order_status_events`, but the client uses one-shot reads (e.g. `HomeCubit.load` runs once and never re-subscribes). The "live tracking" value prop isn't wired. Fine for MVP, but it's the headline feature left on the table.
- Pagination is a hard `limit: 50` on history with no cursor/infinite scroll — will silently truncate power users.

---

## 7. Security — 7.5/10

**Strengths:**
- **RLS is the real boundary** and it's comprehensive (per-table policies, JWT-role helpers, `security definer` RPCs, employee status-only trigger). The client is *not* trusted for authorization or money — correct posture.
- `Env` is a clean single-reader with fail-loud validation for missing keys. Secrets aren't hardcoded; `.env.EXAMPLE` uses placeholders; `.gitignore` present.
- Validation exists on both sides (client `AuthValidators`, server RPC checks).

**Problems:**
- **No client-side route/session guard** (§1/§5). RLS protects *data*, but the app will still *render* privileged screens to a signed-out user and rely on repository failures. Defense-in-depth wants a router `redirect` on auth state — cheap, and currently absent.
- **`.env` is bundled as a Flutter asset** (`pubspec` `assets: - .env`). The anon/publishable key is designed to be public, so this is *acceptable*, but it's worth an explicit note: never let any non-public secret near that file, since assets are trivially extractable from the built app. Document the invariant.
- No token-refresh-failure UX path beyond emitting `AuthUnauthenticated` (which, without a router guard, doesn't actually navigate the user anywhere). So a mid-session logout leaves the user on a now-broken screen.

---

## 8. Performance — 7.5/10

**Strengths:**
- Liberal `const`, decomposed widgets → tight rebuild scopes.
- Query design is performance-aware: embedded relations avoid N+1, `.limit()` bounds reads, `.maybeSingle()` where appropriate, single-order refetch after a rating write instead of refetching lists.
- App-scoped `HomeCubit` avoids a reload storm when other flows refresh it — a considered choice.

**Problems:**
- **Images are unoptimized for the network future.** Everything is `Image.asset` today; there's no `cached_network_image` (not even a dependency) for the avatars/banners/service-icons the backend already stores in Storage. The moment those go live, you'll re-download images every build.
- **Fixed dimensions** (§3) — not a perf bug, but no `LayoutBuilder`-based sizing.
- **Whole-state rebuilds** on the large `CreateOrderState` (no `buildWhen`/`select`) — will matter on the Review step as it grows.
- No lazy pagination (hard `limit: 50`), no list virtualization concerns addressed for large histories.
- `dio`/`connectivity_plus` shipped-but-unused inflate the dependency graph (build size, transitive risk) for zero benefit.

---

## 9. Portfolio Quality — 8/10

- **Startup CTO:** ✅ Would be impressed. The server-authoritative backend, RLS, and clean separation say "this person can ship a real product, not just a screen." The unused deps and missing auth guard would come up in the interview and slightly dent the "attention to detail" read.
- **Senior Flutter engineer:** ✅ Mostly impressed, with reservations. They'll admire the architecture and comments, then immediately spot the `copyWith` null bug, the duplicated `_guard`, the dead i18n wiring, and the router with no redirect. Those are exactly the things a senior probes for, so *fixing them before showing this raises the ceiling a lot.*
- **Product design manager:** ⚠️ Partially. Strong token system and consistent empty/error/loading states read well; but non-functional i18n/RTL, weak accessibility, no dark theme, no responsiveness, and onboarding-every-launch are the things a design leader notices first.

The codebase is **90th-percentile for a portfolio** and would clear most bars — but it currently *undersells itself* by shipping visible half-features and one embarrassing latent bug.

---

## Critical issues (must fix before merge)

1. **`copyWith` cannot clear nullable fields** (`CreateOrderDraft`, and the same hand-rolled pattern in other models). Concrete bug: applied promo codes can't be removed. Fix with `freezed` or sentinel/`clearX` flags.
2. **Router has no auth guard.** Add a `GoRouter.redirect` + `refreshListenable` bound to `AuthCubit` so: signed-in users skip splash/onboarding/login; signed-out users can't land on `/`, `/orders`, `/profile`; token-refresh failure navigates to login.
3. **Splash never checks session** and **onboarding shows every launch** — resolve first-screen based on auth + a persisted "onboarding seen" flag.
4. **Remove or use the dead dependencies** `dio`, `connectivity_plus`, and `json_annotation` (no codegen). Either implement what they imply (offline/connectivity, JSON codegen) or delete them.
5. **Client pricing defaults drift from the backend** (`10/0.08` vs seed `30/0.14`). Render the estimate only after `GetPricingSettings` resolves, or show a skeleton — don't display a wrong total.

## Important improvements

6. **Extract the duplicated repository error-mapping** (`_guard`) and the **Edge-Function envelope check** into shared `core/` helpers.
7. **Wire localization** (`flutter_localizations`, `supportedLocales`, `locale`, a `LocaleCubit` that drives `AppTypography.forLocale`) — or drop the bilingual claim.
8. **Promote `AppColors` into a `ThemeExtension`** for parity with typography and to unlock dark theme / Material component theming.
9. **Address selection in Create Order** — add a pickup/delivery address step (or at least distinct fields), and validate "has a saved address" at flow entry, not at submit.
10. **Tighten the analyzer.** `analysis_options.yaml` is bare `flutter_lints`. Add `strict-casts`, `strict-raw-types`, and a stronger lint set (e.g. `very_good_analysis`) — the manual-cast style makes this high-value.
11. **Add repository/datasource tests and a router/redirect test.** The 22 existing tests are good (use cases + cubits + one widget test) but stop at the domain/presentation seam; the data layer and routing (where the real bugs are) are untested.

## Nice-to-have improvements

12. `cached_network_image` before Storage-backed images go live.
13. Realtime subscriptions on `orders`/`order_status_events` to deliver the live-tracking promise.
14. `buildWhen`/`context.select` on the large `CreateOrderState`.
15. Responsiveness pass (breakpoints/`LayoutBuilder`) for tablet/web targets.
16. Accessibility pass: `Semantics`, focus order, min font sizes, non-color status cues.
17. Split DI into per-feature modules; consider cursor pagination for history.
18. Reconcile the two order-status representations into one source-of-truth mapping.

---

## Final answer — would I hire this candidate for a Mid/Senior Flutter role?

**Mid-level: yes, confidently. Senior: yes with conditions — a strong "hire," not a "strong hire."**

**Why yes:** The things that are hard to teach are present. This person understands layered architecture and applies it *with judgment* (the Cubit-lifecycle reasoning, the `ShellRoute`-scoped draft, the RLS + server-authoritative pricing) rather than by rote. They write the best code comments I've seen in a portfolio, they think about failure and empty states, and they built a real backend with row-level security instead of faking it. That is squarely senior-capable systems thinking.

**Why the conditions:** A senior is defined as much by what they *don't* ship. This submission ships a **latent bug in the core order model** (`copyWith`), **three unused dependencies**, a **fully built-then-unwired i18n system**, and a **router that ignores the auth state it already tracks**. Individually minor; together they signal a gap between "can architect" and "finishes to a production bar." In the interview I'd ask them to (a) find the `copyWith` bug from a failing "remove promo" test, (b) explain why the app boots to onboarding for a logged-in user, and (c) justify `dio` being in the pubspec. Strong answers move this from "hire" to "strong hire" immediately.

**Bottom line:** I'd extend an offer at **mid-to-senior**, calibrate the exact level on those follow-ups, and tell them plainly: *fix the five Critical items before this is your headline portfolio project — right now it's a 7.5 that reads like a 6 to anyone who opens `pubspec.yaml` and the router first, when it should read like the 8.5 the architecture deserves.*
