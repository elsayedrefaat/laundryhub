# 05 — Implementation Roadmap

Phased plan to build the Cleanzy backend and its portals. **Phase 1 is the minimum MVP backend** — the smallest set that turns the current mock-driven customer app into a real product without changing the app's repository contracts. Later phases add the Admin Portal, Employee Portal, richer engagement, and analytics.

Guiding principle: every phase item maps to an existing app contract (an abstract repository) or an explicitly new capability. The app was built so that swapping in Supabase-backed repositories at the `get_it` registration requires **no** change to use cases, cubits, or widgets — Phase 1 should honor those existing method signatures wherever possible.

> **Supabase revision.** Backend is Supabase (Postgres + Auth + Storage + Realtime). Auth is **Supabase Auth**; roles live on `profiles` (`customer`/`employee`/`admin`/`super_admin`). `app_settings` replaces PricingConfig. `banners` and `activity_logs` are added. Payment methods, persisted cart, scheduling slots/capacity, and membership tier are **out of MVP** (future). Concrete schema and migration order: `06_SUPABASE_ARCHITECTURE.md`.

---

## Phase 0 — Foundations (prerequisite)

Not a feature, but required before any endpoint is useful.

- Backend project, environment/config, and a database implementing the entities in `04_DATABASE_PLAN.md`.
- API conventions: auth scheme (bearer token), error envelope that maps cleanly to the app's `Failure.message` (user-safe strings), pagination convention, id formats.
- Seed the catalog with the app's existing stable slugs (`wash-and-iron`, `iron-only`, `dry-clean`, `special-care`; `small`/`medium`/`large`; `blanket`/`curtain`/`carpet`/`bulky`) so existing Quick Reorder data resolves.
- Create the Supabase project; configure Auth providers (email/password, Google, Apple); add the `handle_new_user` trigger and the access-token role hook; enable RLS by default.
- Seed `app_settings` (`tax_rate` 0.08, `shipping_fee` 10, `currency` EGP).
- CI, environments (dev/staging/prod), secrets management.

**Exit criteria:** deployable skeleton, health check, one authenticated echo endpoint.

---

## Phase 1 — MVP backend (customer app becomes real)

Goal: the existing customer app runs against a real backend, end to end, with no fabricated data. Scope is deliberately minimal.

### 1.1 Authentication & identity *(highest priority — unblocks everything)*
- **Supabase Auth**: register (name, email/phone, password), login, logout; sessions/tokens are SDK-managed.
- `profiles` row auto-provisioned on signup (`role = customer`) with role mirrored into the JWT for RLS.
- Social sign-in (Google/Apple) — can be deferred to 1.x if OAuth setup is heavy; email/password auth is the true minimum.
- RLS gates all data access below by `auth.uid()` and role.
- **App impact:** replace the auth UI stubs with Supabase client calls; wire "Log out"; Splash resolves the Supabase session → Home/Login. *(New app code, not just a repository swap, since auth is currently stubbed.)*
- **Deferred within MVP:** phone-verification OTP, password reset, remember-me lifetime tuning, 2FA (MFA) enforcement.

### 1.2 Catalog
- `GET` services, bag options, special items (with stable ids + prices + active flags).
- **App impact:** Supabase-backed `CreateOrderRepository` replaces `InMemoryCreateOrderRepository` — same interface.

### 1.3 Order creation + server-authoritative pricing
- `POST /orders/quote` — server computes subtotal, shipping, tax, promo, total from ids (replaces client `CreateOrderDraft` math as the source of truth; the client keeps computing for instant display but confirms against the quote).
- `POST /orders` — create/persist an order in initial status; return created order + orderNumber.
- Promo validation endpoint (replaces hardcoded `SAVE20`); flat + percent support.
- Enforce delivery ≥ pickup + 1 day server-side.
- **App impact:** Review "Confirm" calls `POST /orders` instead of only showing the dialog; promo field hits the real endpoint.

### 1.4 Orders read + tracking
- `GET /orders` (active + history), `GET /orders/{id}`, status + timeline events, submit rating.
- **App impact:** Supabase-backed `OrdersRepository` replaces in-memory; add fetch-by-id for detail/deep-link (migration from `extra`-passed objects).
- **Note:** timeline is initially seeded at order creation; real progression comes from Phase 2 (Employee Portal). Until then, status can advance via Admin or a simple internal tool.

### 1.5 Addresses CRUD
- List / create / update / **delete** / set-default (add the missing delete).
- **App impact:** Supabase-backed `AddressesRepository`; wire Create Order's Review address and Home's location selector to real addresses.

### 1.6 Profile read/update
- `GET /profile`, `PUT /profile` (name, email), preferences persistence (notifications toggle, language, security flags).
- **App impact:** Supabase-backed `ProfileRepository`; toggles/settings persist instead of in-memory.

**Phase 1 exit criteria:** a user can register/login, browse the real catalog, build and **actually place** an order with a server-computed total, see it in Orders with a status/timeline, rate a delivered order, manage addresses, and edit profile/preferences — all persisted. No `InMemory*` repository remains in the app.

---

## Phase 2 — Admin Portal (React) + Employee Portal

Goal: operational control of the business and the mechanism that drives real order tracking.

### 2.1 Staff identity & roles
- Employee accounts, roles (admin, employee), permissions, staff login (shares identity system).

### 2.2 Employee Portal (order fulfilment)
- Employee login; view assigned orders / queue; view order detail (items, address, schedule).
- **Update order status** — the primary action; each update writes an `OrderStatusEvent` that the customer app's tracking timeline reads. This is what makes tracking real.
- Status lifecycle (example, TBD with ops): Confirmed → Pickup Scheduled → Picked Up → In Progress → Out for Delivery → Delivered (+ Cancelled).

### 2.3 Admin Portal — operations
- **Orders:** list/filter/search, view detail & timeline, manual status change, cancel, assign to employees.
- **Customers:** list, profiles, per-customer order history, membership tier, suspend/reactivate.
- **Employees:** CRUD, roles, assignment, workload view.

### 2.4 Admin Portal — catalog & config
- **Categories:** CRUD service categories (new grouping layer).
- **Products/Services:** CRUD services, bags, special items; prices; availability; "most popular"; manage stable slugs.
- **Promotions:** CRUD promo codes with type/value/validity/limits (retires hardcoded `SAVE20`).
- **Banners:** CRUD Home promo banners (image upload to the `banners` bucket, action/deep-link, schedule window).
- **Settings:** manage `app_settings` (tax rate, shipping fee, currency; extensible for business hours/cities later).

### 2.5 Audit logging
- Write `activity_logs` entries for important admin/employee actions (status changes, catalog/promo/config edits, role changes); Admin can review them.

**Phase 2 exit criteria:** staff manage catalog/promos/banners/config from the Admin Portal; employees advance orders and their updates flow into the customer tracking timeline; important actions are audited; the app no longer depends on any hardcoded business config.

---

## Phase 3 — Engagement & notifications

- **Notifications:** persist per-user notifications + read state (`mark as read`); Admin compose/send campaigns; deep-link to orders.
- **Push delivery:** device-token registration, FCM/APNs integration, triggered on status changes and campaigns.
- **Home aggregation refinement:** real greeting, active order, and reorder history sourced from live data; backend-driven promo banner.
- **Phone verification / password reset / 2FA enforcement** if deferred from Phase 1.

**Exit criteria:** customers receive real, timely notifications (in-app + push) tied to their order lifecycle.

---

## Phase 4 — Payments & account depth

- **Payment methods:** store/manage methods (provider tokens), build the Profile payment screen, wire checkout to a payment provider.
- **Change password**, real **i18n** catalog (Arabic/French), **live chat / FAQ** content for Help & Support.
- Membership tier rules formalized and computed.

**Exit criteria:** end-to-end paid checkout; account/settings screens fully functional (no remaining no-ops from `technical_debt.md`).

---

## Phase 5 — Analytics & scale

- **Admin analytics:** order volume, revenue, active customers, ratings, service popularity, employee performance.
- Reporting/exports; capacity-aware scheduling; multi-city/expansion config; observability & performance hardening.

**Exit criteria:** business has data-driven visibility and the platform scales beyond a single operation.

---

## Priority & dependency summary

| Phase | Theme | Depends on | Unblocks |
|---|---|---|---|
| 0 | Foundations | — | everything |
| 1 | MVP backend | 0 | a real customer app |
| 2 | Admin + Employee Portals | 1 | real tracking, catalog/config control |
| 3 | Notifications & engagement | 1 (2 for triggers) | retention |
| 4 | Payments & account depth | 1 | monetization, full settings |
| 5 | Analytics & scale | 2 | business insight |

### Minimum viable cut
If time-boxed hard, the **true MVP** is Phase 1 sections 1.1–1.4 (auth, catalog, order creation, orders/tracking read). Addresses (1.5) and Profile (1.6) can trail by days without blocking the core "place and track an order" loop, since both currently degrade gracefully to in-memory.

---

## Cross-cutting requirements (all phases)

- **Contract fidelity:** honor existing abstract repository signatures so app-side changes stay at the `get_it` registration where possible. Where a new capability has no existing contract (auth, order creation), add the smallest new interface following the same `Either<Failure, T>` + use-case pattern.
- **Server-authoritative money:** tax, shipping, promo, and totals computed server-side; client math becomes display-only.
- **User-safe errors:** every API error maps to a friendly `Failure.message`.
- **Stable ids:** never break the shared catalog ids the app relies on.
- **Shared order-status model:** one status vocabulary across customer app, Employee Portal, and Admin Portal.

---

## Assumptions

1. No driver application is in scope at any phase (explicitly excluded).
2. Order status lifecycle labels are illustrative; final vocabulary is set with operations in Phase 2.
3. Payment provider choice is a later business decision (Phase 4).
4. Real i18n, live chat, and FAQ content are post-MVP (Phase 4), consistent with the current `technical_debt.md` ledger.
5. Scheduling capacity limits are introduced only if operations require them; the app functions with fixed periods until then.
