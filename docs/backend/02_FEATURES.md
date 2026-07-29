# 02 — Features

Complete inventory of every feature in the Cleanzy customer app, its current implementation status, whether it needs a backend, and the future Admin/Employee Portal features that will manage or extend it.

> **Supabase revision.** Auth is handled by **Supabase Auth** (no custom credential/session). Roles (`customer`/`employee`/`admin`/`super_admin`) live on a single `profiles` table. **Payment methods** and a **persisted cart** are out of MVP. The Admin Portal also manages **banners** (home) and reads an **activity log** (audit). See `06_SUPABASE_ARCHITECTURE.md`.

Legend for **Backend?**: **Yes** = requires a real backend to function properly · **Partial** = works locally but needs backend for persistence/correctness · **No** = pure client/UI.

---

## 1. Customer app — feature inventory

### 1.1 Onboarding & entry

| Feature | Current state | Backend? | Notes |
|---|---|---|---|
| Splash screen | Timed 2s, routes to onboarding | No | Future: session/first-screen resolution point |
| Onboarding slides | 3 static slides, swipeable | No | Content hardcoded; no "seen" flag persisted |

### 1.2 Authentication

| Feature | Current state | Backend? | Notes |
|---|---|---|---|
| Login (email/phone + password) | UI stub → Home | **Yes** | No real auth/token/session |
| Sign up (name, email/phone, password, confirm) | UI stub → Home | **Yes** | Client-side validation only |
| Remember me | UI toggle, no effect | **Yes** | Needs persistent session |
| Forgot password | Snackbar "not available" | **Yes** | Needs reset flow |
| Social sign-in (Google / Apple) | UI stub → Home | **Yes** | Needs OAuth integration |
| Logout | No-op | **Yes** | No session to end today |
| Phone verification | Phone shown "verified", no flow | **Yes** | Implies OTP/verification (not designed) |

### 1.3 Home dashboard

| Feature | Current state | Backend? | Notes |
|---|---|---|---|
| Greeting (user name) | Fixed sample | **Yes** | From user profile |
| Pickup location selector | Bottom sheet, local update | Partial | Should read saved addresses; selection not persisted |
| Active order card (number, pickup label, status, progress) | Fixed sample | **Yes** | From orders service |
| Quick Reorder list | Fixed sample | **Yes** | From user's order history; carries catalog ids |
| Promo banner | Static | Partial | Could be backend-driven campaign |
| Schedule Pickup CTA | Enters Create Order | No | Navigation only |

### 1.4 Browse services & Create Order

| Feature | Current state | Backend? | Notes |
|---|---|---|---|
| Service catalog (4 services) | Hardcoded | **Yes** | Stable ids required |
| Bag options (3 sizes + "popular") | Hardcoded | **Yes** | Prices from backend |
| Special items (4 items + qty) | Hardcoded | **Yes** | Prices from backend |
| Draft accumulation across steps | In-memory cubit | No | Transient by design (not a saved cart) |
| Schedule pickup/delivery + slot rules | Client rule: delivery ≥ pickup+1d | Partial | Real slot availability/capacity needs backend |
| Promo code validation | Hardcoded `SAVE20` | **Yes** | Real promo engine |
| Price breakdown (subtotal/shipping/tax/total) | Client-computed const rates | **Yes (recommended)** | Should be server-authoritative quote |
| Confirm / place order | Dialog only, no persistence | **Yes** | Core order-creation gap |
| Reorder prefill (from Home) | Resolves ids against catalog | Partial | Depends on catalog + history |

### 1.5 Orders & tracking

| Feature | Current state | Backend? | Notes |
|---|---|---|---|
| Active order + timeline (4 steps) | Fixed sample, static timeline | **Yes** | Real status updates (Employee Portal drives these) |
| Order history (delivered/cancelled) | Fixed sample | **Yes** | From orders service |
| Order detail (receipt, line items, totals) | Fixed sample | **Yes** | |
| ETA label | Static string | **Yes** | |
| Order rating (1–5) | In-memory persist | Partial | Needs persistence + moderation |
| Receipt affordance (active order) | Placeholder note | **Yes** | No price breakdown for active orders yet |

### 1.6 Addresses

| Feature | Current state | Backend? | Notes |
|---|---|---|---|
| List saved addresses | In-memory (2 samples) | **Yes** | |
| Add / edit address | In-memory | **Yes** | |
| Set default (single default) | In-memory rule enforced | **Yes** | |
| Delete address | Not implemented | **Yes** | Gap — no delete in UI/repo today |
| Use address in Create Order | Hardcoded on Review | **Yes** | Not yet wired to addresses feature |

### 1.7 Notifications

| Feature | Current state | Backend? | Notes |
|---|---|---|---|
| Notification list | Fixed sample | **Yes** | |
| Unread indicator | Static flag | **Yes** | Needs read-state persistence |
| Mark as read | Not implemented | **Yes** | Gap |
| Push delivery | Not implemented | **Yes** | Needs FCM/APNs + tokens |

### 1.8 Profile & settings

| Feature | Current state | Backend? | Notes |
|---|---|---|---|
| View profile (name, phone, email, avatar) | In-memory | **Yes** | Avatar is placeholder only |
| Profile stats (orders, tier, next pickup) | In-memory | **Yes** | Derivation rules TBD |
| Edit profile (name, email) | In-memory persist | **Yes** | Phone read-only/verified |
| Payment methods | No-op (no screen) | **Yes** | `paymentMethodLabel` is display-only |
| Order history entry | Navigates to Orders | No | |
| Help & support | Screen exists; chat + FAQ no-ops | Partial | Chat/FAQ need backend/content |
| Notifications toggle | Optimistic, not persisted | **Yes** | |
| Language | Persists label; no i18n catalog | Partial | Real i18n out of MVP scope |
| Security (Face ID, 2FA) | In-memory persist | **Yes** | Local biometric + server 2FA |
| Change password | No-op | **Yes** | |
| App version | Static string | No | |

---

## 2. Features that require a backend (MVP shortlist)

The minimum set the backend must deliver for the app to stop being a mock. Detailed in `05_IMPLEMENTATION_ROADMAP.md` Phase 1:

1. **Auth & identity** — register, login, session/token, logout, (phone verification).
2. **Catalog** — services, bag options, special items with stable ids and prices.
3. **Order creation** — turn a `CreateOrderDraft` into a persisted order with a server-computed total.
4. **Orders read + tracking** — list active/history, order detail, status timeline.
5. **Addresses CRUD** — list, create, update, delete, default.
6. **Profile read/update** — profile fields + preferences.
7. **Pricing/promo** — server-authoritative quote and promo validation.

Everything else (notifications delivery, payment methods, ratings, dashboard aggregation refinements) layers on after.

---

## 3. Future features — Admin Portal (React)

The Admin Portal is the operational back office. It manages the same entities the customer app consumes, plus staff and configuration.

| Domain | Admin capabilities |
|---|---|
| **Orders** | View all orders; filter by status/customer/date; view detail & timeline; manually change status; cancel/refund; assign to employees; see server-computed totals |
| **Categories** | Create/edit service categories that group products/services (new grouping concept above the current flat service list) |
| **Products / Services** | CRUD services, bag options, and special items; set prices; toggle availability; mark "most popular"; manage the stable ids the app depends on |
| **Customers** | View customer list & profiles; order history per customer; contact info; membership tier management; suspend/reactivate accounts |
| **Employees** | CRUD employee accounts; roles/permissions; assign employees to orders; view workload |
| **Notifications** | Compose/send notifications & promo campaigns to customers; templates; audience targeting |
| **Promotions** | Create/manage promo codes (replacing hardcoded `SAVE20`); discount type, value, validity window, usage limits |
| **Banners** | Create/manage Home promo banners (image, action/deep-link, schedule window, active flag) via the `banners` table |
| **Settings** | Global config via extensible `app_settings` (tax rate, shipping fee, currency to start; business hours/cities later) |
| **Audit log** | Read the `activity_logs` audit trail of admin/employee actions |
| **Analytics** (later phase) | Orders volume, revenue, active customers, ratings, service popularity |

Scheduling slots/capacity is **future scope**, not MVP.

## 4. Future features — Employee Portal

Narrower, operational tool for staff who process orders. **No driver app exists or is planned.**

| Domain | Employee capabilities |
|---|---|
| **Assigned orders** | See orders assigned to them / their queue |
| **Order status updates** | Advance an order through its lifecycle (e.g. Confirmed → Picked Up → In Progress → Out for Delivery → Delivered) — this is the primary Employee action and what drives the customer's tracking timeline |
| **Order detail** | View items, address, schedule, and customer notes needed to fulfil the order |
| **Authentication** | Employee login with role-scoped permissions (shares the identity system with Admin) |

> **Key integration point.** The customer app's tracking timeline (`OrderTimelineStep` / `TimelineStepStatus`) is currently static sample data. In the target system, **employees updating order status in the Employee Portal is what generates those timeline events**, which the customer app then reads. The order status model must be shared across all three surfaces.

---

## 5. Assumptions

1. "Categories" (Admin) is a **new** grouping layer above today's flat service list; the current app has no category concept. Introduced to match the requested Admin scope.
2. Membership tier rules, "next pickup" derivation, and reorder-history selection logic are business-defined and not specified in the current code.
3. Payment is out of MVP scope beyond storing a display label; a real payment integration is a separate future decision.
4. Notification "types" in the app (`delivery`, `delivered`, `offer`) are **visual** treatments, not a backend taxonomy — the backend type field can differ and be mapped in the client.
