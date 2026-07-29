# 06 — Supabase Architecture

The final backend architecture for the Cleanzy MVP on **Supabase** (Postgres + Auth + Storage + Realtime). This supersedes the auth/session and pricing-config decisions in earlier docs (which have been updated to match). It defines the concrete tables, columns, relationships, foreign keys, indexes, RLS strategy, Auth integration, Storage buckets, Realtime usage, naming conventions, and migration order.

**No SQL yet.** This is the schema contract to review before migrations are written.

Design goals: keep it **simple, scalable, and aligned with the current Flutter app**. Authentication is delegated entirely to Supabase Auth; authorization is role-based via a single `profiles` table.

---

## 1. Scope changes applied in this revision

| Change | Result |
|---|---|
| Supabase Auth | `auth_credentials` and `sessions` **removed** — handled by Supabase Auth. Only a `profiles` table links to `auth.users`. |
| Roles | Single `profiles` table with a `role` field: `customer`, `employee`, `admin`, `super_admin`. All permissions are role-based. |
| MVP trimming | `payment_methods` and `order_drafts` **removed** from scope. |
| Settings | `pricing_config` **replaced** by a generic, extensible `app_settings` key/value table (seeded with `tax_rate`, `shipping_fee`, `currency`). |
| Notifications | Add `target_type` + `target_id` for deep-link navigation. |
| Audit | New `activity_logs` table for admin/employee actions. |
| Banners | New `banners` table for Admin-managed home banners. |
| Future-only | `schedule_slots`, capacity, and membership tier are **documentation-only** recommendations, not built in MVP. |

---

## 2. Naming conventions

- **Tables:** `snake_case`, plural (`orders`, `order_items`, `activity_logs`).
- **Columns:** `snake_case`, singular. Primary key is always `id`.
- **Foreign keys:** `<referenced_singular>_id` (`user_id`, `order_id`, `service_id`, `category_id`).
- **Timestamps:** `created_at`, `updated_at` (UTC `timestamptz`); soft-delete via `deleted_at` where needed.
- **Booleans:** positive phrasing with `is_`/`has_` prefix (`is_active`, `is_default`, `is_read`).
- **Enums:** Postgres `enum` types named `<concept>_type` / `<concept>_status` (`user_role`, `order_status`, `notification_target_type`).
- **Money:** `numeric(10,2)`; never floats. Currency held once in `app_settings` for MVP (single currency).
- **Primary keys:** `uuid` default `gen_random_uuid()`, except `profiles.id` which **equals** `auth.users.id`.
- **Catalog ids:** the app relies on stable string ids (e.g. `wash-and-iron`). These are stored as a separate `slug` column (unique), while `id` remains a uuid — the app resolves catalog by `slug`.
- **Image/storage columns:** store a **bucket-relative storage path** only (suffix `_path`, e.g. `avatar_path`, `image_path`) — never a public URL. Flutter builds the URL via the Storage SDK. See §8.

---

## 3. Enum types

| Enum | Values | Used by |
|---|---|---|
| `user_role` | `customer`, `employee`, `admin`, `super_admin` | `profiles.role` |
| `order_status` | `pending`, `confirmed`, `pickup_scheduled`, `picked_up`, `in_progress`, `out_for_delivery`, `delivered`, `cancelled` | `orders.status`, `order_status_events.status` |
| `slot_period` | `morning`, `afternoon` | `orders.pickup_period`, `orders.delivery_period` |
| `order_item_kind` | `service`, `bag`, `special_item` | `order_items.kind` |
| `promo_discount_type` | `flat`, `percent` | `promo_codes.discount_type` |
| `notification_target_type` | `order`, `promo`, `banner`, `none` | `notifications.target_type` |
| `banner_action_type` | `order`, `promo`, `url`, `none` | `banners.action_type` |

> Status vocabulary is shared across the customer app, Employee Portal, and Admin Portal. Labels are illustrative and finalized with operations before migration.

---

## 4. Tables

Each table lists key columns, FKs, and indexes. `created_at`/`updated_at` (timestamptz) are implied on all mutable tables and omitted for brevity unless notable.

### 4.1 `profiles` — customer & staff identity
Links 1:1 to Supabase `auth.users`. Holds app-level identity, role, and profile fields from `ProfileData`.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | **= `auth.users.id`** (FK → `auth.users.id`, on delete cascade) |
| `role` | `user_role` | default `customer` |
| `full_name` | text | |
| `email` | text | mirror of auth email (denormalized for display/search) |
| `phone` | text | nullable |
| `phone_verified` | bool | default false |
| `avatar_path` | text | nullable; **storage object path** (bucket-relative) in `avatars` — not a URL. Flutter builds the URL via the Storage SDK |
| `notifications_enabled` | bool | default true (preference) |
| `language` | text | default `en` |
| `two_factor_enabled` | bool | default false |
| `is_active` | bool | default true (Admin can suspend) |

- **FK:** `id` → `auth.users.id`.
- **Indexes:** PK on `id`; index on `role`; index on `email`; partial index on `is_active`.
- **Notes:** `face_id_enabled` from the app is **device-local** and not stored server-side. `membership_tier`, `orders_count`, `next_pickup` are **not columns** — computed/derived (see §9 future scope for tier).

### 4.2 `addresses` — saved pickup/delivery addresses

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `user_id` | uuid | FK → `profiles.id` (cascade) |
| `label` | text | e.g. "Home", "Work" |
| `street_address` | text | |
| `city` | text | |
| `is_default` | bool | default false |
| `deleted_at` | timestamptz | nullable (soft delete — app lacked delete; added) |

- **Indexes:** index on `user_id`; **partial unique** on (`user_id`) where `is_default` — enforces at most one default per user (replaces the client-only rule).

### 4.3 `service_categories` — Admin grouping (new)

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `slug` | text | unique |
| `name` | text | |
| `sort_order` | int | default 0 |
| `is_active` | bool | default true |

- **Indexes:** unique on `slug`; index on `is_active, sort_order`.

### 4.4 `services` — cleaning services

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `slug` | text | unique — e.g. `wash-and-iron` (app resolves by this) |
| `category_id` | uuid | FK → `service_categories.id` (nullable during migration) |
| `icon_key` | text | maps to a bundled app asset |
| `title` | text | |
| `subtitle` | text | |
| `is_active` | bool | default true |
| `sort_order` | int | default 0 |

- **Indexes:** unique on `slug`; index on `category_id`; index on `is_active, sort_order`.

### 4.5 `bag_options`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `slug` | text | unique — `small`/`medium`/`large` |
| `title` | text | |
| `subtitle` | text | |
| `price` | numeric(10,2) | |
| `is_most_popular` | bool | default false |
| `is_active` | bool | default true |
| `sort_order` | int | |

- **Indexes:** unique on `slug`; index on `is_active`.

### 4.6 `special_items`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `slug` | text | unique — `blanket`/`curtain`/`carpet`/`bulky` |
| `name` | text | |
| `price` | numeric(10,2) | |
| `is_active` | bool | default true |
| `sort_order` | int | |

- **Indexes:** unique on `slug`; index on `is_active`.

### 4.7 `orders` — order header
Central entity. Totals are **server-computed** at creation from catalog + `app_settings` + promo.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `order_number` | text | unique, human-readable (e.g. `LX-9630`) |
| `user_id` | uuid | FK → `profiles.id` |
| `status` | `order_status` | default `pending` |
| `pickup_address_id` | uuid | FK → `addresses.id` (restrict/nullable) |
| `delivery_address_id` | uuid | FK → `addresses.id` |
| `pickup_date` | date | |
| `pickup_period` | `slot_period` | |
| `delivery_date` | date | must be ≥ `pickup_date` + 1 (server-enforced) |
| `delivery_period` | `slot_period` | |
| `subtotal` | numeric(10,2) | snapshot |
| `shipping_fee` | numeric(10,2) | snapshot from `app_settings` |
| `tax_amount` | numeric(10,2) | snapshot |
| `promo_code_id` | uuid | FK → `promo_codes.id`, nullable |
| `discount_amount` | numeric(10,2) | default 0 |
| `total` | numeric(10,2) | snapshot |
| `currency` | text | snapshot from `app_settings` |
| `carrier_label` | text | e.g. "Express Logistics" |
| `eta_label` | text | nullable |
| `assigned_employee_id` | uuid | FK → `profiles.id` (role employee), nullable |
| `completed_at` | timestamptz | nullable |

- **FKs:** `user_id`, `pickup_address_id`, `delivery_address_id`, `promo_code_id`, `assigned_employee_id`.
- **Indexes:** unique on `order_number`; index on `user_id`; index on `status`; index on `assigned_employee_id`; composite on (`user_id`, `status`, `created_at`) for the Active/History split.
- **Constraint:** check `delivery_date > pickup_date`.

### 4.8 `order_items` — priced lines (price-snapshotted)

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `order_id` | uuid | FK → `orders.id` (cascade) |
| `kind` | `order_item_kind` | service / bag / special_item |
| `catalog_slug` | text | the referenced service/bag/item slug |
| `label` | text | snapshot, e.g. "Medium Bag — Wash & Fold" |
| `unit_price` | numeric(10,2) | snapshot |
| `quantity` | int | default 1 |
| `line_total` | numeric(10,2) | |

- **Indexes:** index on `order_id`.
- **Notes:** prices snapshotted so historical receipts stay correct if catalog prices change.

### 4.9 `order_status_events` — tracking timeline
Generated by Employees advancing an order; the app's timeline reads these.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `order_id` | uuid | FK → `orders.id` (cascade) |
| `status` | `order_status` | the status reached |
| `note` | text | nullable |
| `created_by` | uuid | FK → `profiles.id` (employee/admin), nullable for system |
| `created_at` | timestamptz | event time |

- **Indexes:** index on `order_id, created_at`.
- **Notes:** the app derives `completed/current/upcoming` from the event sequence vs. `orders.status`.

### 4.10 `order_ratings`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `order_id` | uuid | FK → `orders.id`, unique (one rating per order) |
| `user_id` | uuid | FK → `profiles.id` |
| `stars` | int | check 1–5 |
| `comment` | text | nullable (not in current UI) |

- **Indexes:** unique on `order_id`; index on `user_id`.

### 4.11 `promo_codes`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `code` | text | unique (case-insensitive), e.g. `SAVE20` |
| `discount_type` | `promo_discount_type` | flat / percent |
| `discount_value` | numeric(10,2) | |
| `valid_from` | timestamptz | nullable |
| `valid_to` | timestamptz | nullable |
| `usage_limit` | int | nullable (global) |
| `per_user_limit` | int | nullable |
| `min_order_value` | numeric(10,2) | nullable |
| `is_active` | bool | default true |

- **Indexes:** unique on lower(`code`); index on `is_active`.
- **Notes:** current app used flat `20`; `flat` covers it. Optional `promo_redemptions` join can enforce per-user limits later.

### 4.12 `app_settings` — generic, extensible config (replaces PricingConfig)
Key/value store so new settings need no schema change.

| Column | Type | Notes |
|---|---|---|
| `key` | text PK | e.g. `tax_rate`, `shipping_fee`, `currency` |
| `value` | jsonb | typed value (number/string/object) |
| `description` | text | nullable |
| `updated_by` | uuid | FK → `profiles.id`, nullable |
| `updated_at` | timestamptz | |

- **Seed:** `tax_rate` = `0.08`, `shipping_fee` = `10`, `currency` = `"EGP"` (tax/shipping match current client constants; currency set to EGP).
- **Notes:** `jsonb` value keeps it future-proof (e.g. adding `business_hours`, `supported_cities` later). Read by the order-quote logic.

### 4.13 `notifications`

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `user_id` | uuid | FK → `profiles.id` (cascade) |
| `type_key` | text | visual treatment (delivery/delivered/offer) |
| `title` | text | |
| `description` | text | |
| `target_type` | `notification_target_type` | **new** — order/promo/banner/none |
| `target_id` | uuid | **new** — id of the deep-link target, nullable |
| `is_read` | bool | default false |

- **Indexes:** index on `user_id, created_at`; partial index on (`user_id`) where not `is_read` (unread badge).
- **Notes:** `target_type` + `target_id` power deep-link navigation (e.g. tap → order detail).

### 4.14 `banners` — Admin-managed home banners (new)

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `title` | text | |
| `subtitle` | text | nullable |
| `image_path` | text | **storage object path** (bucket-relative) in `banners` — not a URL. Flutter builds the URL via the Storage SDK |
| `action_type` | `banner_action_type` | order/promo/url/none |
| `action_target` | text | id or URL, nullable |
| `is_active` | bool | default true |
| `sort_order` | int | default 0 |
| `starts_at` | timestamptz | nullable |
| `ends_at` | timestamptz | nullable |

- **Indexes:** index on `is_active, sort_order`; index on (`starts_at`, `ends_at`) for scheduling.

### 4.15 `activity_logs` — audit trail (new)
Records important admin/employee actions.

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `actor_id` | uuid | FK → `profiles.id` (who acted) |
| `actor_role` | `user_role` | snapshot of role at action time |
| `action` | text | e.g. `order.status_changed`, `service.updated`, `promo.created` |
| `entity_type` | text | e.g. `order`, `service`, `promo_code` |
| `entity_id` | uuid | nullable |
| `metadata` | jsonb | before/after or context, nullable |
| `created_at` | timestamptz | |

- **Indexes:** index on `actor_id, created_at`; index on `entity_type, entity_id`.
- **Notes:** append-only; no update/delete. Written by backend logic (Edge Functions / triggers), not by clients directly.

### 4.16 `device_tokens` — push (Phase 3, listed for completeness)

| Column | Type | Notes |
|---|---|---|
| `id` | uuid PK | |
| `user_id` | uuid | FK → `profiles.id` (cascade) |
| `platform` | text | ios/android/web |
| `token` | text | unique |
| `last_seen_at` | timestamptz | |

- **Indexes:** unique on `token`; index on `user_id`.
- **Notes:** included in the schema plan but delivered in Phase 3 (notifications/push), not Phase 1.

---

## 5. Relationships (textual ERD)

```
auth.users 1───1 profiles

profiles 1───* addresses
profiles 1───* orders                (as customer: user_id)
profiles 1───* orders                (as employee: assigned_employee_id)
profiles 1───* order_status_events   (created_by)
profiles 1───* order_ratings
profiles 1───* notifications
profiles 1───* device_tokens
profiles 1───* activity_logs         (actor_id)

service_categories 1───* services
services / bag_options / special_items  ─(by slug snapshot)→ order_items

orders 1───* order_items
orders 1───* order_status_events
orders 1───0..1 order_ratings
orders *───1 addresses (pickup)
orders *───1 addresses (delivery)
orders *───0..1 promo_codes

app_settings   → read by order quote/creation
banners        → standalone, Admin-managed
```

---

## 6. Supabase Auth integration

- **Auth is Supabase Auth.** No custom credential/session tables. Email/password and OAuth (Google/Apple) are configured in Supabase Auth providers.
- **Profile provisioning:** a `handle_new_user` trigger on `auth.users` (after insert) creates a matching `profiles` row with `role = customer` and copies `full_name`/`email` from the signup metadata. `profiles.id = auth.users.id`.
- **Roles live in `profiles.role`.** For RLS efficiency, the role is also mirrored into the JWT via a custom access-token hook / `raw_app_meta_data.role`, so policies can read the role from the token without an extra query. `app_metadata` is server-writable only (clients can't self-promote).
- **Role changes** (e.g. promoting a customer to employee) are Admin-only actions performed server-side, which update both `profiles.role` and the auth metadata, and write an `activity_logs` entry.
- **Staff vs. customer:** same auth system, distinguished purely by `role`. Employee/Admin portals gate access on `role in (employee, admin, super_admin)`.
- **Phone verification, password reset, MFA:** handled by Supabase Auth features (OTP, reset emails, TOTP) rather than custom tables. `two_factor_enabled` in `profiles` reflects the user's choice.

---

## 7. RLS strategy

RLS is **enabled on every table**. Policies are role-aware, reading the role from the JWT. Helper predicates (as SQL functions later): `is_admin()` = role in (`admin`,`super_admin`); `is_staff()` = role in (`employee`,`admin`,`super_admin`).

| Table | Customer | Employee | Admin / Super_admin |
|---|---|---|---|
| `profiles` | read/update **own** row (not `role`) | read own; read customers on assigned orders | read/update all; `super_admin` only may change `role` to/from `admin` |
| `addresses` | full CRUD where `user_id = auth.uid()` | read for assigned orders | read all |
| `service_categories`, `services`, `bag_options`, `special_items` | read where `is_active` | read | full CRUD |
| `orders` | read/insert **own**; no status edits | read/update **assigned** (status only) | full |
| `order_items` | read own order's items; insert via order creation | read for assigned orders | full |
| `order_status_events` | read own order's events | insert/read for **assigned** orders | full |
| `order_ratings` | insert/read/update **own** | read for assigned | read all |
| `promo_codes` | **no direct read**; validated via function/Edge Function | none | full CRUD |
| `app_settings` | **no direct read** (values applied server-side in quote); optionally read `currency` | none | full (admin); write `super_admin`-gated for sensitive keys |
| `notifications` | read/update (`is_read`) **own** | none | insert (send) via admin/service role |
| `banners` | read where `is_active` and within schedule window | read | full CRUD |
| `activity_logs` | none | insert own actions (via backend) | read all; no update/delete (append-only) |
| `device_tokens` | full CRUD **own** | none | none |

Principles:
- **Ownership** via `auth.uid() = user_id` for customer-owned rows.
- **Assignment** via `orders.assigned_employee_id = auth.uid()` for employee access.
- **Sensitive logic** (promo validation, order quote/creation, role changes, sending notifications) runs in **Edge Functions / SQL functions with `security definer`**, not via broad client policies — clients never compute their own totals or read all promo codes.
- **`super_admin`** is the only role that can manage `admin` accounts and sensitive `app_settings`.

---

## 8. Storage buckets

| Bucket | Public? | Contents | Access |
|---|---|---|---|
| `avatars` | private (signed URLs) | user profile photos | owner read/write; referenced by `profiles.avatar_path` |
| `banners` | public read | Admin home-banner images | admin write; public read (marketing images); referenced by `banners.image_path` |
| `service-icons` | public read | optional service/category imagery beyond bundled assets | admin write |

**Storage-path convention:** the database **never stores public URLs**. Image columns hold the **bucket-relative storage object path** (`storage_path`) only — `profiles.avatar_path`, `banners.image_path`, and any future image column. Flutter resolves the displayable URL at runtime via the Supabase Storage SDK (`getPublicUrl` for public buckets, `createSignedUrl` for private ones like `avatars`). This keeps URLs, bucket visibility, and signing policy out of the data and changeable without a migration.

Notes: MVP can ship without any uploads (avatar is a placeholder, service icons are bundled), but the buckets are defined so Admin/Profile features slot in without a schema change. Storage RLS mirrors table RLS (owner-scoped `avatars`, admin-only writes elsewhere).

---

## 9. Realtime subscriptions

Supabase Realtime is used where the app benefits from live updates:

| Channel / table | Subscriber | Purpose |
|---|---|---|
| `orders` (filtered `user_id = me`) | Customer app | Live status changes on the active order (Home card + Orders Active tab) |
| `order_status_events` (filtered by `order_id`) | Customer app (order detail) | Live timeline updates as an employee advances the order |
| `orders` (filtered `assigned_employee_id = me`) | Employee Portal | New/updated assigned orders in the queue |
| `orders` (all) | Admin Portal | Live ops dashboard |
| `notifications` (filtered `user_id = me`) | Customer app | New notification → in-app badge (complements push in Phase 3) |

Realtime respects RLS, so filters must align with the policies in §7. MVP can start with polling and enable Realtime on `orders`/`order_status_events` first (highest UX value: live tracking).

---

## 10. Recommended migration order

Ordered so every FK target exists before it's referenced.

1. **Enum types** (`user_role`, `order_status`, `slot_period`, `order_item_kind`, `promo_discount_type`, `notification_target_type`, `banner_action_type`).
2. **`profiles`** + `handle_new_user` trigger on `auth.users` + access-token role hook.
3. **`app_settings`** (+ seed `tax_rate`, `shipping_fee`, `currency`).
4. **`service_categories`** → **`services`** → **`bag_options`** → **`special_items`** (+ seed with existing app slugs/prices).
5. **`addresses`**.
6. **`promo_codes`**.
7. **`orders`** → **`order_items`** → **`order_status_events`** → **`order_ratings`**.
8. **`notifications`**, **`banners`**, **`device_tokens`**.
9. **`activity_logs`**.
10. **RLS policies** + helper functions (`is_admin`, `is_staff`) for all tables.
11. **Edge Functions / RPCs**: `create_order` (quote + persist), `validate_promo`, `change_user_role`, `send_notification`.
12. **Storage buckets** (`avatars`, `banners`, `service-icons`) + storage policies.
13. **Enable Realtime** on `orders`, `order_status_events`, `notifications`.

---

## 11. Future scope (documentation only — NOT built in MVP)

These are recorded as recommendations and intentionally excluded from the MVP schema:

- **`schedule_slots` / capacity** — bookable pickup/delivery slots with per-slot limits. MVP uses the app's fixed morning/afternoon periods with no capacity control. Add when operations need booking limits.
- **Membership tier** — the app shows a "Gold" tier, but earning rules are undefined. Recommended future implementation: either a computed value from order history or a `membership_tiers` reference table + a `profiles.tier_id` FK. Not stored in MVP.
- **`promo_redemptions`** — per-user promo usage tracking, only if `per_user_limit` needs enforcement.
- **`payment_methods`** — removed from MVP; reintroduce with a real payment provider (store provider tokens only, never card data).
- **`order_drafts`** — persisted/abandoned cart, only if resume-later/cross-device carts are wanted. The app's draft is transient by design.

---

## 12. Consistency note

This document is the source of truth for the backend schema. `04_DATABASE_PLAN.md` (conceptual model), `02_FEATURES.md`, `03_USER_FLOWS.md`, and `05_IMPLEMENTATION_ROADMAP.md` have been updated to reflect Supabase Auth, the removed entities (`payment_methods`, `order_drafts`, credentials/sessions), the `app_settings` replacement, the added `activity_logs`/`banners`, the notification deep-link fields, and the future-only status of schedule slots/capacity/membership tier.
