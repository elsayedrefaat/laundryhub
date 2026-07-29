# Features

A feature-by-feature tour of what's implemented, grounded in the actual
`lib/features/` modules — not an aspirational list.

## Authentication (`lib/features/auth/`)
- Email/password sign-up and sign-in via Supabase Auth.
- **Guest (anonymous) sign-in** — lets a user explore the app without
  creating an account; anonymous sessions are a real Supabase Auth session,
  not a client-side fake.
- Forgot-password flow.
- **Session-aware routing**: the `go_router` redirect guard reacts to
  sign-in, sign-out, and token expiry in real time via a
  `refreshListenable` bound to `AuthCubit` — there's no manual "check auth
  then navigate" scattered across screens.

## Onboarding (`lib/features/onboarding/`)
- Shown once per install (persisted via `shared_preferences`); returning or
  already-signed-in users skip straight past it.

## Home (`lib/features/home/`)
- Personalized greeting, an active-order tracking card, quick reorder,
  the user's pickup location, and a promo banner.

## Create Order (`lib/features/create_order/`)
A 4-step guided flow: **service → bag & special items → schedule → review.**
- Delivery date is always constrained to pickup + at least 1 day.
- Promo codes are validated **server-side** via the `validate_promo` Edge
  Function/RPC — never trusted client math.
- The price breakdown renders a **skeleton loading state until the
  authoritative price arrives** from the server; the UI never shows a
  provisional total that could later change.
- A bounded, 5-minute TTL in-memory cache fronts the four admin-managed
  catalog reads (services, bags, special items, pricing settings) so
  re-entering the flow doesn't re-fetch static catalog data every time — a
  failed fetch is deliberately never cached, so a transient error can't
  lock in a permanent failure.

## Orders (`lib/features/orders/`)
- Active-order tracking timeline.
- Order history with receipts and the ability to submit a rating
  (`submit_order_rating`).

## Addresses (`lib/features/addresses/`)
- Saved addresses with **exactly one default**, switched atomically via the
  `set_default_address` RPC (no window where two addresses are both/neither
  default).

## Notifications (`lib/features/notifications/`)
- Per-user notification list with deep-link targets into the relevant
  screen (e.g., an order update notification opens that order).

## Profile & Settings (`lib/features/profile/`)
- Edit profile, security toggles.
- **Language: English / Arabic**, with full RTL mirroring and the Cairo
  variable font swapped in for Arabic — not just a string-table swap.

## Role model (backend-enforced, not yet surfaced client-side)
Postgres models four roles — `customer`, `employee`, `admin`,
`super_admin` — via RLS policies and helper functions
(`is_admin()`, `is_staff()`, `is_super_admin()`, `is_service_role()`), and
mirrors the role into the Supabase JWT's `app_metadata`. **The Flutter
client has no role-awareness yet** — every screen assumes "customer." This
is a known, deliberate gap (see [`ROADMAP.md`](ROADMAP.md)), not an
oversight: there's no employee/admin-facing UI yet, so there's nothing to
gate.

## Deliberately out of scope (MVP cuts, not defects)
Payments/refunds, push-notification dispatch (the `device_tokens` table
exists but nothing sends to it yet), membership-tier earning rules, and a
real help/chat/FAQ flow are all static no-ops today. These were conscious
scope decisions during the original build, documented in
[`docs/TECH_DEBT.md`](docs/TECH_DEBT.md) rather than silently dropped.
