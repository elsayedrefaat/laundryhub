# 01 — Project Analysis

**Product:** Cleanzy — a laundry pickup, cleaning, and delivery service.
**Current build:** Flutter customer app (MVP), single platform codebase (Android / iOS / web scaffolding present).
**Backend status today:** none. Every feature is backed by an in-memory repository returning fixed sample data. This document analyzes that app so a backend can be designed to replace those repositories without changing the app's contracts.

> **Reading note.** This is an analysis of the *existing* app. Where the app implies a backend behavior that is not actually specified in code, it is written here as a labelled **Assumption**, not invented business logic.

> **Supabase revision.** The backend was subsequently decided to be **Supabase** (Postgres + Auth + Storage + Realtime): auth via Supabase Auth, role-based access via a single `profiles` table, `app_settings` for config, plus `banners` and `activity_logs`. Payment methods, persisted cart, scheduling capacity, and membership tier are out of MVP. This analysis of the app is unchanged; the concrete backend design is in `06_SUPABASE_ARCHITECTURE.md`.

---

## 1. App architecture

### 1.1 Pattern

The app uses **Clean Architecture + Feature-First** with **BLoC/Cubit** for state and **`get_it`** for dependency injection. Each feature is a vertical slice, internally layered:

```
lib/features/<feature>/
├── data/         # repository implementations (currently in-memory)
│   └── repositories/
├── domain/       # framework-free business core
│   ├── entities/       # immutable models (Equatable)
│   ├── repositories/   # abstract contracts
│   └── usecases/       # single-purpose operations
└── presentation/ # UI
    ├── cubit/          # Cubit + sealed state classes
    ├── pages/          # screens
    └── widgets/        # feature-scoped widgets
```

Cross-cutting layers:

| Layer | Location | Responsibility |
|---|---|---|
| Core | `lib/core/` | `Failure` base type, `UseCase`/`NoParams` contracts, shared utils (`DateLabels`) |
| Design system | `lib/design_system/` | Tokens (colors, typography, spacing, radius, shadows, icons) + shared widgets |
| DI | `lib/di/injection_container.dart` | Registers repositories, use cases, and cubits with `get_it` |
| Routing | `lib/routing/` | `go_router` route table, tab shell, cross-feature nav payloads |

### 1.2 Key architectural conventions

- **Error handling** uses `fpdart`'s `Either<Failure, T>`. Every repository and use case returns `Future<Either<Failure, T>>`. `Failure.message` is guaranteed safe to show to the user as-is.
- **Use cases** implement `UseCase<Result, Params>` (or take `NoParams`). They are thin pass-throughs over repositories today, but give the app a stable seam for business rules.
- **Cubits** are registered as **factories** (fresh per screen), repositories and use cases as **lazy singletons**.
- **Cubit-per-route:** most screens get their own Cubit instance scoped to the route. Two flows deliberately share one Cubit across several screens via a `ShellRoute`: **Create Order** (4 steps share one `CreateOrderCubit` so the draft survives step navigation) and **Addresses** (list + add/edit share one `AddressesCubit`).
- **State shape:** two idioms coexist. Simple screens use **sealed states** (`Initial / Loading / Loaded / Error`). The Create Order flow uses a **single immutable state** with per-section status enums (`CatalogStatus`, `PromoStatus`) plus an accumulating `draft`.
- **No cross-feature domain dependencies.** Home and Create Order both need a "service icon" concept and reorder needs catalog ids; rather than importing each other's entities, they duplicate a small enum and pass **plain ids** through a routing-layer payload (`CreateOrderPrefill`). The backend must keep these ids stable and shared.

### 1.3 Navigation architecture

`go_router` with:

- Four standalone top routes: `/splash`, `/onboarding`, `/login`, `/signup`.
- A `StatefulShellRoute.indexedStack` hosting the three tabs — **Home (`/`)**, **Orders (`/orders`)**, **Profile (`/profile`)** — behind one fixed bottom nav bar.
- Detail/secondary routes outside the shell: order detail, edit profile, language, security, help, notifications.
- Two nested `ShellRoute`s that scope a shared cubit: Create Order (4 steps) and Addresses (2 screens).

Complex objects are passed between routes via `GoRouterState.extra` (e.g. `TrackedOrder`, `ProfileData`, `SavedAddress`, `CreateOrderPrefill`). **Implication for backend:** the app currently navigates with fully-hydrated objects in memory; with a real backend, some detail screens may instead need to fetch by id. This is a migration point, noted per screen in `03_USER_FLOWS.md`.

---

## 2. Feature-by-feature analysis

### 2.1 Splash

Timed branded screen (2s) that routes to Onboarding. No data, no Cubit. **No backend need**, though it is the natural place for a future "resolve session / decide first screen" check (see auth gap below).

### 2.2 Onboarding

Three static intro slides (`PageView`) ending at Login. Content is hardcoded in the widget. **No backend need** for MVP. (Assumption: onboarding is shown every launch today — there is no "seen onboarding" flag persisted.)

### 2.3 Auth (Login / Sign Up)

Two fully-built forms with client-side validation (`AuthValidators`: required fields, min-6 password, confirm-password match) plus "remember me", "forgot password", and Google/Apple social buttons.

**Critical finding:** auth is entirely a **UI stub**. `_signIn`, `_createAccount`, `_socialSignIn` all just `context.go(home)` on valid input. There is **no** authentication, no token, no session, no user identity, no logout target (Profile's "Log out" is a documented no-op because there is nothing to log out to). **This is the single largest missing backend requirement** — every other feature implicitly belongs to "the signed-in user" but no such concept exists yet.

### 2.4 Home

Loads `HomeData`: greeting name, current pickup location label, one optional **active order** (order number, pickup label, status, progress fraction), and a **Quick Reorder** list (past orders repeatable in one tap). "Schedule Pickup" enters Create Order; a Quick Reorder card enters Create Order at step 2 pre-filled via `CreateOrderPrefill` (service id + bag id + special-item quantities). Location can be changed via a bottom sheet (local UI update only, not persisted).

### 2.5 Create Order (4-step flow)

The core conversion flow. One `CreateOrderCubit` + `CreateOrderDraft` across:

1. **Select Service** — pick one of 4 services (Wash & Iron, Iron Only, Dry Clean, Special Care).
2. **Bag & Items** — pick one bag size (Small/Medium/Large, Medium flagged "Most Popular") + optional special items (Blanket, Curtain, Carpet, Bulky) with quantity steppers.
3. **Schedule** — pickup date/period + delivery date/period. Business rule enforced in the cubit: **delivery date is always ≥ pickup date + 1 day**.
4. **Review** — address, service details, schedule, promo code, and price breakdown; Confirm.

**Pricing math lives in the client** (`CreateOrderDraft`): `subtotal = bag + Σ(item.price × qty)`, `shipping = 10` (flat const), `tax = (subtotal + shipping) × 0.08`, `total = subtotal + shipping + tax − promoDiscount`. Promo validation hits the repository; only `SAVE20` (flat 20 off) is accepted today.

**Critical finding:** Confirm does **not** place an order. It shows a success dialog and navigates away. No order is created, persisted, or sent anywhere. The "active order" that later appears on Home/Orders is unrelated fixed sample data. **Order creation is a core missing backend requirement.**

### 2.6 Orders (list + detail + tracking)

Two tabs: **Active** (one in-transit `TrackedOrder` with a 4-step timeline: Order Confirmed → Pickup Scheduled → Picked Up → Out for Delivery) and **History** (delivered/cancelled past orders with line items, shipping, tax, and an optional 1–5 rating). Order detail shows the timeline (active) or receipt + rating (completed). Rating is submitted via `SubmitOrderRating` and persists **in memory only** for the session.

### 2.7 Addresses

Saved addresses list (label, street, city, one default). Add/edit form; saving a default clears any other default. Persists in memory for the session. Reached from Profile. (Note: Create Order's Review screen shows a **hardcoded** address — it is not yet wired to this feature.)

### 2.8 Notifications

Read-only list of notification cards (delivery / delivered / offer visual types, title, description, relative time label, unread flag). No mark-as-read, no push, no persistence. Pure display of fixed data.

### 2.9 Profile & Settings

Profile hero (name, avatar placeholder, phone marked "verified"/read-only, email, stats: orders count, membership tier, next pickup) plus grouped setting rows:

- **Account:** Edit profile (name + email editable; phone read-only), Saved addresses, Payment methods (**no-op**, no screen).
- **Activity:** Order history, Help & support (screen exists; chat + FAQ rows are **no-ops**).
- **Preferences:** Notifications toggle (optimistic, not persisted), Language (persists label only; no real i18n catalog), Security (Face ID + 2FA toggles persist in memory; "Change password" **no-op**).
- **Log out** (**no-op** — no auth to end).

Edit profile / language / security each use their own `ProfileCubit` instance and persist through the repository so the choice survives the fresh instance.

---

## 3. Consolidated user flows (summary)

Detailed step-by-step flows, including alternate/error/recovery paths, are in `03_USER_FLOWS.md`. At a glance:

| # | Flow | Entry | Terminal |
|---|---|---|---|
| 1 | Launch & onboarding | App open | Login |
| 2 | Authentication | Login/Signup | Home (stubbed) |
| 3 | Home dashboard | Tab | — |
| 4 | Browse services / Create Order | Home CTA or Quick Reorder | Confirmation → Orders/Home |
| 5 | Cart / draft & pricing | Within Create Order | Review |
| 6 | Checkout / confirm | Review step | Success dialog |
| 7 | Orders & tracking | Tab / notification | Order detail |
| 8 | Order rating | Delivered order detail | Rated |
| 9 | Addresses | Profile | Saved |
| 10 | Notifications | Home/Profile bell | — |
| 11 | Profile & settings | Tab | — |

**Note on "Cart":** this app has **no persistent cart**. The "cart" is the transient `CreateOrderDraft` held in the Create Order cubit and discarded when the flow is left. This is called out explicitly in the flows and database docs.

---

## 4. Missing backend requirements (gap summary)

Ordered by how blocking each is for a real product. Full phasing is in `05_IMPLEMENTATION_ROADMAP.md`.

| # | Gap | Evidence in code | Severity |
|---|---|---|---|
| 1 | **Authentication & identity** — no login, token, session, or user record | Auth pages route to Home on valid input; "Log out" is a no-op | Blocking |
| 2 | **Order creation / placement** | Review "Confirm" only shows a dialog; no persistence | Blocking |
| 3 | **Order & tracking data source** | `InMemoryOrdersRepository` fixed data; timeline is static | Blocking |
| 4 | **Service / bag / special-item catalog** | `InMemoryCreateOrderRepository` hardcodes catalog | Blocking |
| 5 | **Promo code validation** | Only `SAVE20` accepted, hardcoded | High |
| 6 | **Pricing / tax / shipping rules** | Computed client-side with const rates (shipping 10, tax 8%) | High (should be server-authoritative) |
| 7 | **Addresses persistence** | In-memory only; lost on restart; not linked to orders | High |
| 8 | **Profile / account data** | In-memory; phone "verified" with no verification flow | High |
| 9 | **Notifications source + push + read state** | Static list, no unread persistence, no delivery | Medium |
| 10 | **Home dashboard aggregation** | Greeting, active order, reorder history all fixed | Medium |
| 11 | **Payment methods** | Row is a no-op; `paymentMethodLabel` is a display string only | Medium |
| 12 | **Order rating persistence** | In-memory only | Medium |
| 13 | **Real i18n / language, change-password, live chat, FAQ content** | Documented no-ops in `technical_debt.md` | Low (MVP) |
| 14 | **Session/first-screen resolution & onboarding-seen flag** | Splash always → onboarding → login | Low |

### 4.1 Design decisions the backend must respect

- **Stable shared ids.** Service ids (`wash-and-iron`, `iron-only`, `dry-clean`, `special-care`), bag ids (`small`, `medium`, `large`), and special-item ids (`blanket`, `curtain`, `carpet`, `bulky`) are referenced across features (Quick Reorder resolves them against the live catalog). The catalog API must expose stable ids.
- **Server-authoritative pricing (recommendation).** Tax/shipping/promo are business rules; moving them server-side prevents client tampering and keeps totals consistent with the eventual Admin Portal. The `CreateOrderDraft` math should become a *display* of a server quote.
- **User-safe error messages.** The `Failure.message` contract means the Supabase-backed repository should map errors (auth, Postgres, RLS) to friendly strings.
- **Contract stability.** Every repository is an abstract interface; swapping in Supabase-backed implementations at the `get_it` registration should require **no** change to use cases, cubits, or widgets — provided the backend can satisfy the existing method signatures.

---

## 5. Assumptions log (this document)

1. Onboarding is shown on every launch; there is no persisted "onboarding seen" flag.
2. "Membership tier" (Gold), "next pickup" label, and "orders count" on Profile are derived/display values with no defined earning rules — treated as backend-computed fields, rules TBD by business.
3. The single currency/locale is implied by hardcoded `$` and English labels; multi-currency is out of scope.
4. Phone is "verified" but no verification mechanism exists; a real backend implies an OTP/verification flow (not designed here).
5. There is exactly one active order at a time in the current model (Home shows one; Orders "Active" shows one). Whether the product allows multiple concurrent active orders is a business decision — flagged in the database plan.
