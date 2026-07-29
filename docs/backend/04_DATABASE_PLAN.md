# 04 — Database Plan

Entity-level (conceptual) data model for the Cleanzy backend, derived from the app's existing entities and flows. **No SQL.** This describes *what* must be stored, *why*, and how entities relate.

> **Revised for Supabase.** The backend is Supabase (Postgres + Auth + Storage + Realtime). Authentication is delegated to **Supabase Auth**, so the earlier `AuthCredential`/`Session` entities are **removed** — only a `profiles` table links to `auth.users`. `PaymentMethod` and `OrderDraft` are **removed from MVP**. `PricingConfig` is **replaced** by a generic `app_settings` table. `activity_logs` and `banners` are **added**. Schedule slots, capacity, and membership tier are **future-only**. The concrete, column-level schema (FKs, indexes, RLS, buckets, migration order) lives in **`06_SUPABASE_ARCHITECTURE.md`** — this document remains the conceptual overview and is kept consistent with it.

Where the current app hardcodes or omits something, the entity is still listed with its source noted and any open question flagged as **(Assumption)**.

---

## 1. Entity overview

| # | Entity | Purpose | Serves |
|---|---|---|---|
| 1 | Profile (User) | Identity, role & profile; 1:1 with `auth.users` | Auth, Profile, Home, ownership of everything |
| 2 | Address | Saved pickup/delivery addresses | Addresses, Create Order, Home location |
| 3 | ServiceCategory | Grouping of services (Admin concept) | Catalog, Admin |
| 4 | Service | A cleaning service offering | Catalog, Create Order, Orders |
| 5 | BagOption | Selectable bag size + price | Catalog, Create Order |
| 6 | SpecialItem | Optional add-on item + price | Catalog, Create Order |
| 7 | Order | A placed order (header) | Create Order, Orders, tracking |
| 8 | OrderItem / OrderLine | Priced line within an order | Order detail, receipt |
| 9 | OrderStatusEvent | Timeline entry / status history | Tracking, Employee updates |
| 10 | OrderRating | Customer's 1–5 rating of an order | Orders, Analytics |
| 11 | PromoCode | Discount codes & rules | Create Order pricing, Admin |
| 12 | Notification | Per-user records + deep-link target | Notifications |
| 13 | DeviceToken | Push tokens per user/device | Push delivery (Phase 3) |
| 14 | Banner | Admin-managed home banners | Home, Admin |
| 15 | ActivityLog | Audit of admin/employee actions | Admin, Employee, compliance |
| 16 | AppSettings | Generic config (tax_rate, shipping_fee, currency, …) | Server-authoritative pricing & config |

**Identity & authorization:** there is **no** separate credential/session or Employee entity. Supabase Auth owns credentials and sessions; a single **`profiles`** table (linked to `auth.users`) carries a `role` field (`customer` / `employee` / `admin` / `super_admin`). Staff are just profiles with a staff role. See `06_SUPABASE_ARCHITECTURE.md` §6–§7.

**Removed from MVP:** `PaymentMethod`, `OrderDraft` (see §8). **Future-only:** `ScheduleSlot` / capacity, membership tier (see §8).

---

## 2. Core entities

### 2.1 Profile (User)
**Why:** Every feature implicitly belongs to "the signed-in user," but no user record exists today. This is the anchor of the whole model.
**Identity source:** **Supabase Auth** owns credentials, sessions, tokens, OAuth, password reset, and MFA. The app's only user table is **`profiles`**, whose `id` **equals** `auth.users.id` (1:1). A trigger provisions a `profiles` row on signup.
**Role:** a single `role` field — `customer` / `employee` / `admin` / `super_admin` — drives all authorization (RLS). Staff are profiles with a staff role; there is no separate Employee table.
**Fields (from `ProfileData` + auth):** id, role, full_name, email, phone (+ `phone_verified`), avatar_path (nullable — Supabase Storage object path, not a URL), preference fields (notifications_enabled, language, two_factor_enabled), is_active, createdAt. Derived/computed (not columns): ordersCount, nextPickup.
**Relationships:** one Profile has many Addresses, Orders (as customer), Notifications, DeviceTokens, ActivityLogs; may be assigned many Orders (as employee).
**Notes:** `membershipTier`, `ordersCount`, `nextPickup` are display values with **no defined earning/derivation rules (Assumption)** — count/next-pickup computed from Orders; **membership tier is future-only** (see §8). Face ID is device-local and not stored. Phone verification uses Supabase Auth OTP.

> **Removed:** the previous `AuthCredential` and `Session` entities no longer exist — Supabase Auth replaces them entirely.

### 2.3 Address
**Why:** Saved addresses are in-memory only today and lost on restart; also needed to replace Create Order's hardcoded review address and Home's location selector.
**Fields (from `SavedAddress`):** id, userId, label, streetAddress, city, isDefault.
**Relationships:** belongs to User; referenced by Orders (pickup/delivery). At most one default per user (enforced in app logic — must be enforced server-side).
**Notes:** current app has no **delete** — schema should still support soft-delete/removal. Geo-coordinates would be needed for any future maps/routing (not in current model).

---

## 3. Catalog entities

### 3.1 ServiceCategory
**Why:** The Admin scope explicitly manages "Categories." The current app has a **flat** service list with no category — this is a new grouping layer.
**Fields:** id, name, sortOrder, isActive.
**Relationships:** one Category has many Services. **(Assumption:** services will be grouped under categories in the Admin Portal; the customer app may or may not surface categories in MVP.)

### 3.2 Service
**Why:** The 4 services are hardcoded in `InMemoryCreateOrderRepository`; Admin must manage them and the customer app references them by stable id.
**Fields (from `ServiceOption`):** id (stable string, e.g. `wash-and-iron`), categoryId, iconType/imageRef, title, subtitle, isActive, sortOrder.
**Relationships:** belongs to Category; referenced by OrderItems (an order's chosen service).
**Notes:** the app maps `iconType` to a bundled asset; backend can store an icon key rather than an asset path.

### 3.3 BagOption
**Why:** Hardcoded bag sizes/prices; prices must be backend-owned.
**Fields (from `BagOption`):** id (`small`/`medium`/`large`), title, subtitle, price, isMostPopular, isActive, sortOrder.
**Relationships:** referenced by OrderItems.

### 3.4 SpecialItem
**Why:** Hardcoded add-ons; prices backend-owned.
**Fields (from `SpecialItem`):** id (`blanket`/`curtain`/`carpet`/`bulky`), name, price, isActive, sortOrder.
**Relationships:** referenced by OrderItems (with a quantity).

> **Shared-id requirement.** Service/Bag/SpecialItem ids are used across features (Quick Reorder resolves them against the live catalog). These ids must be stable and never silently reused.

---

## 4. Order entities

### 4.1 Order (header)
**Why:** The central missing capability — Confirm currently persists nothing. Needed for creation, listing, tracking, and history.
**Fields (from `TrackedOrder` + `CreateOrderDraft`):** id, orderNumber (human, e.g. `LX-9630`), userId, status (see status model), pickupAddressId, deliveryAddressId, pickupDate + pickupPeriod, deliveryDate + deliveryPeriod, subtotal, shippingFee, taxAmount, promoCodeId (nullable), discountAmount, total, currency, title/carrierLabel (e.g. "Express Logistics"), etaLabel (nullable), createdAt, completedAt (nullable).
**Relationships:** belongs to User; has many OrderItems; has many OrderStatusEvents; has one optional OrderRating; references two Addresses (pickup/delivery) and an optional PromoCode; **(future)** assigned to an Employee.
**Business rules to enforce server-side:** delivery date ≥ pickup date + 1 day (currently only client-enforced); total recomputed from items + config + promo (don't trust client).
**(Assumption)** Whether a user can have **multiple concurrent active orders** is undecided — the app shows exactly one "active" order. Schema supports many; product rule TBD.

### 4.2 OrderItem / OrderLine
**Why:** Order detail/receipt shows priced lines (`OrderLineItem`); needed to reconstruct what was ordered and its price at time of purchase.
**Fields:** id, orderId, kind (service | bag | specialItem), referencedId (service/bag/item id), label (snapshot, e.g. "Medium Bag — Wash & Fold"), unitPrice (snapshot), quantity, lineTotal.
**Relationships:** belongs to Order; references a catalog entity.
**Notes:** prices are **snapshotted** onto the line so historical receipts stay correct when catalog prices change.

### 4.3 OrderStatusEvent (timeline)
**Why:** The tracking timeline (`OrderTimelineStep` with `completed`/`current`/`upcoming`) is static sample data. In the target system, **Employees advancing status generate these events**, which the app reads.
**Fields:** id, orderId, statusKey (Order Confirmed, Pickup Scheduled, Picked Up, Out for Delivery, Delivered, Cancelled…), timestamp, note (nullable), createdByEmployeeId (nullable for system events).
**Relationships:** belongs to Order; optionally created by an Employee.
**Notes:** the app derives `completed/current/upcoming` from the sequence + "now"; backend stores actual events and the current status lives on the Order.

### 4.4 OrderRating
**Why:** Customers rate delivered orders (1–5); persisted in-memory only today.
**Fields (from `TrackedOrder.rating`):** id, orderId, userId, stars (1–5), comment (nullable, not in current UI), createdAt.
**Relationships:** one per Order (rating replaces previous per current repo behavior); belongs to User.

---

## 5. Pricing & promotions

### 5.1 PromoCode
**Why:** Only `SAVE20` is hardcoded; Admin must manage real codes with rules.
**Fields:** id, code (e.g. `SAVE20`), discountType (flat | percent — current app uses **flat 20**), discountValue, validFrom, validTo, usageLimit, perUserLimit, minOrderValue (nullable), isActive.
**Relationships:** referenced by Orders (applied code); usage tracked (optionally a PromoRedemption join for per-user limits).
**Notes:** current app returns a flat discount amount; keep discountType flexible for percent codes.

### 5.2 AppSettings (replaces PricingConfig)
**Why:** Shipping (flat 10) and tax (8%) are client constants; should be server-owned and Admin-editable. Rather than a fixed-column pricing table, use a **generic key/value `app_settings`** table so new settings need no schema change.
**Fields:** key (PK), value (jsonb), description, updated_by, updated_at.
**Seed:** `tax_rate` = 0.08, `shipping_fee` = 10, `currency` = "EGP".
**Relationships:** global; consumed by the server-side order-quote calculation. Easily extended later (e.g. `business_hours`, `supported_cities`) without migration.

> **ScheduleSlot / Capacity** is **future-only** — see §8. The MVP keeps the app's fixed morning/afternoon periods with no capacity control.

---

## 6. Engagement & preferences

### 6.1 Notification
**Why:** Notifications are a static list with no persistence, read-state, or delivery.
**Fields (from `AppNotification`):** id, userId, typeKey (delivery | delivered | offer — visual mapping in app), title, description, **target_type** (order | promo | banner | none), **target_id** (nullable — deep-link target), isRead, createdAt.
**Relationships:** belongs to User (Profile); `target_type`/`target_id` reference the deep-link destination (e.g. an Order).
**Notes:** the app's `iconType` is a **visual** treatment — backend type can be richer and mapped client-side. `target_type` + `target_id` replace the earlier single `relatedOrderId` so notifications can deep-link to orders, promos, or banners.

### 6.2 DeviceToken
**Why:** No push exists; delivering notifications needs registered device tokens.
**Fields:** id, userId, platform (ios | android | web), token, createdAt, lastSeenAt.
**Relationships:** belongs to User (many per user).

### 6.3 UserPreference (folded into `profiles`)
**Why:** Notifications toggle, language, and 2FA settings persist in-memory only.
**Where stored:** these are columns **on `profiles`** (notifications_enabled, language, two_factor_enabled) rather than a separate table — one preference set per user, so a 1:1 side table adds no value.
**Notes:** Face ID is inherently device-local and **not** stored server-side. 2FA enablement is handled via Supabase Auth MFA; the flag mirrors the user's choice.

> **Removed from MVP: PaymentMethod.** Profile shows a payment label ("Visa •••• 4291"), but with no payment screen or provider integration in scope, no payment table is built. Reintroduced with a real payment provider later (store provider tokens only, never card data) — see §8.

---

## 7. Staff & audit (Admin / Employee Portals)

### 7.1 Staff = a `profiles` row with a staff role
**Why:** Employee Portal staff update order statuses; Admin manages catalog/config. There is **no separate Employee table** — staff are `profiles` whose `role` is `employee`, `admin`, or `super_admin`. Supabase Auth owns their credentials/sessions exactly as for customers.
**Relationships:** a staff profile may be assigned many Orders; creates OrderStatusEvents and ActivityLogs. Role/permission (RLS) matrix is in `06_SUPABASE_ARCHITECTURE.md` §7.

### 7.2 OrderAssignment (relationship)
**Why:** Admin assigns orders to employees; employees see "their" queue.
**Represented as:** a field `assigned_employee_id` on Order (FK → profiles). **(Assumption:** one assigned employee per order is sufficient for MVP.)

### 7.3 ActivityLog (new)
**Why:** Admin/employee actions (status changes, catalog edits, promo/config changes, role changes) need an audit trail for accountability.
**Fields:** id, actor_id (→ profiles), actor_role (snapshot), action, entity_type, entity_id, metadata (jsonb), created_at.
**Relationships:** belongs to the acting Profile. Append-only (no update/delete); written by backend logic, not clients.

### 7.4 Banner (new)
**Why:** The Home promo banner is static; Admin should manage home banners without a deploy.
**Fields:** id, title, subtitle, image_path (Supabase Storage object path in the `banners` bucket, not a URL), action_type (order | promo | url | none), action_target, is_active, sort_order, starts_at, ends_at.
**Relationships:** standalone, Admin-managed; surfaced on Home. Can be a `target` of a Notification.

---

## 8. Future scope — NOT built in MVP

Recorded as recommendations only; intentionally excluded from the MVP schema.

- **OrderDraft (persisted cart)** — the app's draft is transient by design. Add only if resume-later/cross-device carts are wanted (per-user serialized draft).
- **PaymentMethod** — reintroduce with a real payment provider (provider tokens only).
- **ScheduleSlot / Capacity** — bookable pickup/delivery slots with per-slot limits. MVP uses fixed morning/afternoon periods. Add when operations need capacity control.
- **Membership tier** — the app shows "Gold" but earning rules are undefined. Future: either computed from order history or a `membership_tiers` reference table + `profiles.tier_id`. Not stored in MVP.
- **PromoRedemption** — per-user promo usage tracking, only if `per_user_limit` enforcement is needed.

---

## 9. Relationship map (textual ERD)

```
auth.users 1───1 Profile

Profile 1───* Address
Profile 1───* DeviceToken
Profile 1───* Notification
Profile 1───* Order              (as customer)
Profile 1───* Order              (as assigned employee)
Profile 1───* OrderStatusEvent   (creates)
Profile 1───* ActivityLog        (actor)
(preferences are columns on Profile; roles are the `role` field on Profile)

ServiceCategory 1───* Service
Service        *───* Order      (via OrderItem, kind=service)
BagOption      *───* Order      (via OrderItem, kind=bag)
SpecialItem    *───* Order      (via OrderItem, kind=specialItem)

Order 1───* OrderItem
Order 1───* OrderStatusEvent
Order 1───0..1 OrderRating
Order *───1 Address (pickup)
Order *───1 Address (delivery)
Order *───0..1 PromoCode

AppSettings ──> consumed by Order quote/creation
Banner       ──> standalone (Admin), can be a Notification target
```

---

## 10. Why each table is needed — quick justification

| Entity | One-line justification |
|---|---|
| Profile | Anchors identity (1:1 with `auth.users`) and role; replaces the old User + auth tables |
| Address | Persist addresses (in-memory today), power checkout & Home location |
| ServiceCategory | Admin-requested grouping above the flat service list |
| Service / BagOption / SpecialItem | Replace hardcoded catalog; Admin-managed prices; stable slugs |
| Order | The core missing capability — actually place & keep orders |
| OrderItem | Reconstruct & price what was ordered; historical receipts |
| OrderStatusEvent | Drive the tracking timeline from Employee status updates |
| OrderRating | Persist customer ratings (in-memory today) |
| PromoCode | Replace hardcoded `SAVE20`; real discount rules |
| AppSettings | Move tax/shipping off client constants; generic, extensible config |
| Notification | Persist notifications + read state + deep-link target |
| DeviceToken | Enable push delivery (Phase 3) |
| Banner | Admin-managed home banners |
| ActivityLog | Audit admin/employee actions |

**Identity/auth/preferences/roles** are all handled by **Supabase Auth + the `profiles` table** — no dedicated credential, session, preference, or employee tables.

---

## 11. Assumptions

1. One assigned employee per order for MVP; revisit if orders need multiple handlers.
2. Multiple concurrent active orders per user is allowed by the schema but the product rule is undecided.
3. `membershipTier`, `ordersCount`, and `nextPickup` are computed/business-defined; earning rules TBD (tier is future-only).
4. ScheduleSlot/Capacity is future-only; the app currently uses fixed periods.
5. Phone verification, password reset, and MFA are handled by Supabase Auth, not custom tables.
6. Payment methods and persisted carts are out of MVP scope (future).
