# ADMIN_REQUIREMENTS.md — Cleanzy Admin Dashboard

> **Source of truth.** This document is derived **only** from the existing Cleanzy project: the Supabase migrations (`supabase/migrations/*`), Edge Functions (`supabase/functions/*`), seed data (`supabase/seed.sql`), the Flutter customer app (`lib/**`), and the backend design docs (`docs/backend/*`). Nothing here invents backend behavior. Anything not currently supported by the schema, RLS, or an RPC is isolated in **§16 Recommended Improvements** and labelled as such.
>
> **Scope.** These requirements describe a **React Admin Dashboard** (web) for internal staff — Super Admin, Admin, Employee. It is a *new client* over the *existing* Supabase backend. The customer-facing Flutter app is the reference for what data and operations exist; it is not modified.

---

## 1. Product Overview

**Cleanzy** is a laundry pickup, cleaning, and delivery service. Customers use a Flutter mobile app to schedule a pickup, choose a service (Wash & Iron, Iron Only, Dry Clean, Special Care), pick a bag size and optional special items, apply a promo code, and track their order through a delivery lifecycle. All money is computed **server-side** (never trusted from the client) by SQL RPCs running under `security definer`.

The backend is **Supabase** — PostgreSQL + Auth + Storage + Realtime. Authorization is **role-based** via a single `profiles` table whose `role` is mirrored into the JWT `app_metadata.role` claim, so Row-Level Security (RLS) policies and RPCs can authorize without extra table reads.

The **Admin Dashboard** is the operational back office that the customer app implies but does not yet have a client for. The backend already exposes the operations it needs (order status transitions, employee assignment, catalog/promo/banner CRUD via RLS, notifications broadcast, settings management, audit logs). This dashboard surfaces them to staff.

### 1.1 Roles (defined in the `user_role` enum)

| Role | Enum value | Definition (from migrations) |
|---|---|---|
| **Super Admin** | `super_admin` | Full access **plus** the sole authority to promote/demote `admin`/`super_admin` roles and to change sensitive settings (`tax_rate`, `currency`). |
| **Admin** | `admin` | Full operational access: orders, catalog, promos, banners, notifications, non-sensitive settings, customers, employees. Cannot change admin-level roles or sensitive settings. |
| **Employee** | `employee` | Operational worker. Can read + advance the **status** of orders **assigned to them** only. Can read the customer + addresses tied to those assigned orders. No financial/catalog/admin access. |
| Customer | `customer` | End user of the mobile app. **Not** an admin-dashboard user; listed because the dashboard manages them. |

> **Verbatim security model** (from `20260723130000_auth_security.sql`):
> customer → own data only · employee → own data + orders **assigned** to them (status updates only) · admin → full access · super_admin → full access + sole authority over admin/super_admin roles · service_role (Edge Functions) bypasses RLS for trusted server-side work.

---

## 2. Business Goals

| # | Goal | How the dashboard serves it | Backing in code |
|---|---|---|---|
| G1 | **Fulfil orders reliably** | Ops queue to move orders `pending → … → delivered`, assign employees, record a timeline. | `update_order_status`, `assign_employee`, `complete_order` RPCs; `order_status_events`. |
| G2 | **Server-authoritative money** | Dashboard never recomputes totals; it displays snapshots and manages the inputs (catalog prices, tax, shipping, promos). | `create_order` computes all money; `app_settings`; `promo_codes`. |
| G3 | **Control the catalog** | Manage services, categories, bag options, special items (price, active, sort). | Catalog tables + admin-only RLS write policies. |
| G4 | **Run promotions & marketing** | Manage promo codes and home banners; broadcast notifications. | `promo_codes`, `banners`, `send_notification`. |
| G5 | **Manage people & access** | View/suspend customers; manage employees; Super Admin manages admin roles. | `profiles.is_active`, `role`; `enforce_profile_role_change` trigger. |
| G6 | **Accountability & audit** | Every privileged action is logged and reviewable. | `activity_logs` (append-only) written by every RPC. |
| G7 | **Least privilege** | Enforce that employees can only touch assigned orders' status. | RLS + `enforce_order_update_scope` trigger. |

---

## 3. Complete Feature List

Grouped by module. "Backing" indicates the concrete backend affordance. Features with **no backend affordance today** are flagged and detailed in §16.

### 3.1 Authentication & session
- Staff login (Supabase Auth email/password). Backing: Supabase Auth.
- Role-gated app entry — only `employee`/`admin`/`super_admin` may enter the dashboard. Backing: JWT `app_metadata.role`, `is_staff()`/`is_admin()`.
- Logout, password reset. Backing: Supabase Auth.

### 3.2 Dashboard / operations overview
- KPI summary (orders by status, revenue snapshot, active orders, ratings). Backing: aggregate reads over `orders`, `order_ratings` (see §11 Analytics; some require a recommended view — §16).
- Live ops feed of order status changes. Backing: Realtime on `orders`, `order_status_events`.

### 3.3 Order management
- List/search/filter/sort/paginate all orders. Backing: `orders` (admin RLS = full read).
- Order detail: header, items, price breakdown, addresses, customer, timeline, rating. Backing: `orders`, `order_items`, `order_status_events`, `order_ratings`, `addresses`, `profiles`.
- Advance order status (with note). Backing: `update_order_status` RPC.
- Mark delivered / complete. Backing: `complete_order` RPC.
- Cancel order (status → `cancelled`). Backing: `update_order_status` RPC (`cancelled` is a valid target from any non-final status).
- Assign / reassign employee. Backing: `assign_employee` RPC.
- Manual order creation. Backing: `orders_insert` RLS allows admin insert **(header only — see §16 for a manual-create RPC gap)**.

### 3.4 Employee (staff) management
- List employees; see assigned-order workload. Backing: `profiles` where `role='employee'`, `orders.assigned_employee_id`.
- Promote a customer to employee / demote. Backing: `profiles.role` update via RLS + `enforce_profile_role_change` (admin may set employee↔customer; **admin/super_admin role changes are super_admin-only**).
- Suspend/reactivate (toggle `is_active`). Backing: `profiles.is_active` (admin update).

### 3.5 Customer management
- List/search customers; view profile, orders, addresses, ratings. Backing: `profiles`, `orders`, `addresses`, `order_ratings` (admin read-all).
- Suspend/reactivate customer. Backing: `profiles.is_active`.
- Edit customer profile fields. Backing: `profiles_update` RLS (admin).

### 3.6 Catalog management
- Service categories CRUD (name, slug, sort, active). Backing: `service_categories` admin RLS.
- Services CRUD (title, subtitle, icon_key, category, sort, active). Backing: `services` admin RLS.
- Bag options CRUD (title, subtitle, price, most-popular, sort, active). Backing: `bag_options` admin RLS.
- Special items CRUD (name, price, sort, active). Backing: `special_items` admin RLS.
- Service-icon image upload. Backing: `service-icons` storage bucket (admin write).

### 3.7 Promotions
- Promo codes CRUD (code, type flat/percent, value, windows, usage/per-user limits, min order, active). Backing: `promo_codes` admin RLS.
- Promo usage insight (redemptions count). Backing: derived from `orders.promo_code_id` (see §11).

### 3.8 Banners (marketing)
- Home banners CRUD (title, subtitle, image, action type/target, schedule window, sort, active). Backing: `banners` admin RLS + `banners` storage bucket.

### 3.9 Notifications
- Send a notification to one customer, or broadcast to all active customers. Backing: `send_notification` RPC.
- (Read historical notifications per user.) Backing: `notifications` (admin read-all).

### 3.10 Settings
- View/update non-sensitive app settings (e.g. `shipping_fee`, `business_name`, `support_phone`, `support_email`). Backing: `update_app_settings` RPC (admin).
- Update sensitive settings (`tax_rate`, `currency`). Backing: `update_app_settings` RPC (**super_admin only**).

### 3.11 Audit / activity logs
- View append-only activity log; filter by actor, action, entity. Backing: `activity_logs` (admin read; no update/delete).

---

## 4. Business Rules

All rules below are **enforced in the backend today** unless marked *(recommended)*. Source column cites the migration/function.

| # | Rule | Source |
|---|---|---|
| BR-1 | Money is **server-computed**; client totals are ignored. `total = subtotal + shipping + tax − discount`; `tax = round((subtotal + shipping) × tax_rate, 2)`. | `create_order` |
| BR-2 | Order money fields are **snapshots** at creation (subtotal, shipping_fee, tax_amount, discount_amount, total, currency); catalog price changes never rewrite past orders. | `orders`, `order_items` snapshots |
| BR-3 | `delivery_date` must be **strictly after** `pickup_date` (≥ pickup + 1 day). Enforced by CHECK **and** RPC. | `chk_orders_delivery_after_pickup`, `create_order` |
| BR-4 | Pickup date cannot be in the past. | `create_order` |
| BR-5 | Pickup/delivery period ∈ {`morning`,`afternoon`}. | `slot_period` enum, `create_order` |
| BR-6 | An order can only move forward until finalized. Once `delivered` or `cancelled`, **no further status changes** ("already finalized" conflict). | `update_order_status` |
| BR-7 | Setting status to the current status is rejected ("already in this status"). | `update_order_status` |
| BR-8 | Setting status to `delivered` stamps `completed_at = now()`. | `update_order_status` |
| BR-9 | Every status change writes: an `order_status_events` row, a customer `notification`, and an `activity_logs` entry — atomically. | `update_order_status` |
| BR-10 | Only an **admin/super_admin** or the **assigned employee** may update an order's status. | `update_order_status`, `orders_update` RLS, `enforce_order_update_scope` |
| BR-11 | Employees may change **status/ETA/completion only**; any change to money, schedule, addresses, assignment, etc. is rejected. | `enforce_order_update_scope` trigger |
| BR-12 | Only **admin/super_admin** (or service_role) may assign an order, and the assignee's role must be `employee`/`admin`/`super_admin`. | `assign_employee` |
| BR-13 | Only the **order's customer** may rate it, and only when status = `delivered`; stars 1–5; re-rating overwrites. | `submit_order_rating`, `order_ratings` |
| BR-14 | Promo validation runs **server-side** against a **server-computed subtotal**; customers never read `promo_codes` directly. | `validate_promo`, RLS (promo read = admin only) |
| BR-15 | Promo rules: active flag, `valid_from`/`valid_to` window, `min_order_value`, global `usage_limit`, `per_user_limit`. Discount never exceeds subtotal. | `_validate_promo_amount` |
| BR-16 | Promo `code` is **unique case-insensitively**. | `uq_promo_codes_code on lower(code)` |
| BR-17 | At most **one active default address** per user (partial unique index); switching default is atomic. | `uq_addresses_one_default_per_user`, `set_default_address` RPC |
| BR-18 | **Any** role change requires an admin-level actor; granting/revoking `admin`/`super_admin` is **super_admin-only**. | `enforce_profile_role_change` trigger |
| BR-19 | Changing `profiles.role` re-syncs the JWT `app_metadata.role` (takes effect on next token refresh). | `sync_role_to_auth` trigger |
| BR-20 | Sensitive settings `tax_rate` and `currency` are **super_admin-only**; other settings are admin. | `update_app_settings` |
| BR-21 | Notifications: broadcast targets **active customers only** (`role='customer' and is_active`); single-send targets one user. Title + description required. | `send_notification` |
| BR-22 | Only an active account may place an order (`profiles.is_active`). Suspending a customer blocks new orders. | `create_order` |
| BR-23 | `activity_logs` is **append-only** — no update/delete by anyone. | RLS (insert-only), design note |
| BR-24 | Catalog visibility: customers/employees read only `is_active` rows; admins read all (incl. inactive). | catalog `*_select` RLS |
| BR-25 | Order numbers are generated server-side as `CLZ-<seq>` starting at 1008; unique. | `order_number_seq`, `create_order` |
| BR-26 | Money is `numeric(10,2)`, non-negative (CHECK constraints on price/subtotal/total/etc.). | schema CHECKs |
| BR-27 | Deleting a customer is `restrict`-guarded by orders (`orders.user_id ... on delete restrict`) — customers with orders cannot be hard-deleted; use suspend. | FK `on delete restrict` |

---

## 5. Order Lifecycle

The `order_status` enum defines **8 states**. Below is the lifecycle as enforced by `update_order_status` (forward-only until a terminal state) with the customer-facing notification each transition emits.

```
pending ─ confirmed ─ pickup_scheduled ─ picked_up ─ in_progress ─ out_for_delivery ─ delivered ✔
   │           │              │              │            │               │
   └───────────┴──────────────┴──────────────┴────────────┴───────────────┴──────► cancelled ✖
                         (any non-final status may go to cancelled)
```

| Status | Meaning | Who can set | Notification sent (type_key) | Notes |
|---|---|---|---|---|
| `pending` | Order placed, awaiting confirmation. | System (on create) | "Order placed" (delivery) | Initial state; first `order_status_events` row + notification written by `create_order`. |
| `confirmed` | Business accepted the order. | Admin / assigned employee | "…has been confirmed." (delivery) | |
| `pickup_scheduled` | Pickup slot locked. | Admin / assigned employee | "Pickup scheduled…" (delivery) | |
| `picked_up` | Laundry collected. | Admin / assigned employee | "We have picked up your laundry." (delivery) | |
| `in_progress` | Being cleaned. | Admin / assigned employee | "…now being cleaned." (delivery) | |
| `out_for_delivery` | On the way back. | Admin / assigned employee | "Your laundry is on the way." (delivery) | |
| `delivered` | Completed. **Terminal.** | Admin / assigned employee | "…delivered. Rate your experience!" (delivered) | Sets `completed_at`; unlocks customer rating. |
| `cancelled` | Cancelled. **Terminal.** | Admin / assigned employee | "…has been cancelled." (offer) | Reachable from any non-final state. |

**Transition rules (enforced):** cannot transition out of `delivered`/`cancelled` (BR-6); cannot set the same status (BR-7); target must be a valid enum value; actor must be admin or the assigned employee (BR-10). The backend does **not** currently enforce a strict *sequential* order between intermediate states (e.g. it does not block `pending → out_for_delivery`); it only blocks leaving terminal states and no-op transitions. A stricter state machine is a **recommended improvement** (§16).

> **Assignment vs. status.** Assigning an employee (`assign_employee`) is independent of status and admin-only. An order can be assigned at any point; the assigned employee then gains status-update rights on it.

---

## 6. Customer Lifecycle

Customers are `profiles` rows with `role='customer'`, provisioned automatically by the `handle_new_user` trigger when a Supabase Auth user signs up.

```
sign up (auth.users insert)
   └─► handle_new_user trigger ─► profiles row (role=customer, is_active=true)
          │
          ├─ active: can place orders, save addresses, receive notifications, rate delivered orders
          │
          ├─ suspended (is_active=false, Admin action): cannot place orders (BR-22); data retained
          │
          └─ reactivated (is_active=true)
```

| Stage | Trigger | Admin dashboard capability |
|---|---|---|
| Provisioned | Auth signup | Appears in customer list automatically. |
| Active | default | View profile, orders, addresses, ratings; edit profile; send notification. |
| Suspended | Admin sets `is_active=false` | Blocks new orders (RPC checks active). Existing orders remain. |
| Reactivated | Admin sets `is_active=true` | Restores ordering. |
| Promoted to staff | Admin/Super Admin changes `role` | Becomes employee/admin (governed by BR-18). |

**Hard delete** is guarded: `orders.user_id ... on delete restrict` prevents deleting a customer who has orders (BR-27). Suspension is the operational path. Addresses use **soft delete** (`deleted_at`).

Derived/display fields the mobile app shows (orders count, membership tier, next pickup) are **not columns** — they are computed (membership tier has **no earning rules defined**; see §16 and `06_SUPABASE_ARCHITECTURE.md §9`).

---

## 7. Driver / Employee Lifecycle

> **Terminology.** The project has **no separate "driver" entity**. Field operations (pickup, transit, delivery) are performed by **employees** (`role='employee'`) assigned to orders. "Driver" in the request maps to **assigned employee**. If a distinct driver/courier model is wanted, it is a **Recommended Improvement** (§16).

```
customer/profile ──(Admin/Super Admin promotes role→employee)──► employee
   │
   ├─ unassigned: no order access beyond own
   │
   ├─ assigned (assign_employee sets orders.assigned_employee_id):
   │     • can READ the assigned order, its items, timeline, the customer profile & addresses
   │     • can UPDATE status only (picked_up → in_progress → out_for_delivery → delivered)
   │     • can INSERT order_status_events (as themselves) for assigned orders
   │
   ├─ reassigned (Admin changes assignment)
   │
   └─ suspended (is_active=false) / demoted (role→customer)
```

| Capability | Employee (assigned) | Source |
|---|---|---|
| See assigned orders queue | ✅ read `orders where assigned_employee_id = me` | `orders_select` RLS |
| See customer + addresses of assigned orders | ✅ read-only | `profiles_select`, `addresses_select` RLS (assigned-order clause) |
| Advance status of assigned order | ✅ status fields only | `update_order_status`, `enforce_order_update_scope` |
| Record timeline event | ✅ for assigned orders, as author | `order_status_events_insert` RLS |
| Edit money/schedule/assignment | ❌ blocked | `enforce_order_update_scope` trigger |
| Assign orders to others | ❌ admin-only | `assign_employee` |
| Read all orders / catalog write / promos / settings | ❌ | RLS (admin-gated) |

---

## 8. Notification Flows

Notifications live in the `notifications` table (`type_key` drives visual treatment; `target_type`+`target_id` power deep links). Two production paths exist:

**A. System (automatic) notifications** — written inside RPCs, addressed to the order's customer:

| Event | Written by | type_key | target |
|---|---|---|---|
| Order placed | `create_order` | `delivery` | order |
| Status changed (confirmed/pickup_scheduled/picked_up/in_progress/out_for_delivery) | `update_order_status` | `delivery` | order |
| Delivered | `update_order_status` | `delivered` | order |
| Cancelled | `update_order_status` | `offer` | order |

**B. Admin-initiated notifications** — via `send_notification` RPC:

```
Admin composes (title, description, type_key, target_type, target_id)
   ├─ user_id provided  ─► single recipient
   └─ user_id null      ─► broadcast to ALL active customers (role='customer' AND is_active)
        └─ writes N notification rows + 1 activity_logs entry (recipients count)
```

Rules: title + description required; `target_type ∈ {order, promo, banner, none}`; admin/service_role only (BR-21).

**Delivery channel.** `device_tokens` (ios/android/web) exists for **push** but **no push-send is implemented in MVP** — notifications are in-app rows only. Realtime on `notifications` (filtered `user_id=me`) powers the in-app badge. Push dispatch is a **Recommended Improvement** (§16).

---

## 9. Payment Flows

> **Current state: there is no payment processing in the system.** Payment methods were explicitly **removed from MVP scope** (`06_SUPABASE_ARCHITECTURE.md §11`; the mobile "Payment methods" row is a no-op). There is no `payment_methods` table, no gateway integration, no transaction/charge record.

What **does** exist is the **money model** the dashboard must present and manage:

| Concept | Where | Dashboard responsibility |
|---|---|---|
| Order money snapshot | `orders.subtotal/shipping_fee/tax_amount/discount_amount/total/currency` | **Display only** (read-only receipt). |
| Line items | `order_items.unit_price/quantity/line_total` | Display only. |
| Shipping fee | `app_settings.shipping_fee` | Editable by Admin (settings). |
| Tax rate | `app_settings.tax_rate` | Editable by **Super Admin only**. |
| Currency | `app_settings.currency` (seed `EGP`) | Editable by **Super Admin only**. |
| Discounts | `promo_codes` + `orders.discount_amount` | Managed via promo module; applied at order creation. |

**Implication:** the dashboard treats orders as **unpaid-of-record / cash-or-external** and focuses on fulfilment and pricing configuration. A real payment gateway, refunds, and settlement are **Recommended Improvements** (§16). Do **not** build a "process payment / refund" UI against non-existent backend.

---

## 10. Reports

Reports the dashboard can build **from existing tables** (read-only aggregations; admin RLS grants full read). Items needing a new SQL view/RPC are flagged → §16.

| Report | Source | Notes |
|---|---|---|
| Orders by status (counts) | `orders.status` group-by | Direct. |
| Orders over time (day/week/month) | `orders.created_at` | Direct. |
| Revenue snapshot (sum `total`) | `orders` (filter delivered) | Direct; "revenue" = sum of `total` on delivered orders. |
| Discounts given (sum `discount_amount`) | `orders` | Direct. |
| Promo performance (uses per code) | `orders.promo_code_id` join `promo_codes` | Direct group-by. |
| Employee workload / throughput | `orders.assigned_employee_id`, `order_status_events` | Direct; delivered-per-employee. |
| Average rating / rating distribution | `order_ratings.stars` | Direct. |
| Catalog mix (top services/bags/items) | `order_items.kind/catalog_slug` | Direct group-by. |
| New customers over time | `profiles.created_at` where role=customer | Direct. |
| Activity/audit export | `activity_logs` | Direct; append-only. |
| SLA / time-in-status | `order_status_events` deltas | Needs a **view/RPC** for durations → §16. |

Every report needs **date-range filtering**; large exports should be server-paginated. A materialized/SQL view for dashboards is recommended (§16) to avoid heavy client aggregation.

---

## 11. Analytics (Dashboard KPIs)

KPI tiles for the overview screen, all derivable from existing data:

| KPI | Definition | Source |
|---|---|---|
| Active orders | count where status ∉ {delivered, cancelled} | `orders` |
| Pending confirmation | count where status = `pending` | `orders` |
| Out for delivery | count where status = `out_for_delivery` | `orders` |
| Delivered today | count where status=`delivered` and `completed_at::date = today` | `orders` |
| Revenue (period) | sum `total` where delivered in period | `orders` |
| Avg order value | avg `total` (delivered) | `orders` |
| Discount rate | sum `discount_amount` / sum `subtotal` | `orders` |
| Avg rating | avg `stars` | `order_ratings` |
| Unassigned orders | active orders where `assigned_employee_id is null` | `orders` |
| Active customers | count profiles role=customer, is_active | `profiles` |

**Realtime**: overview and order queue subscribe to `orders` and `order_status_events` so tiles/lists update live (RLS-respecting). A dedicated read-optimized **`admin_dashboard` view/RPC** is recommended for efficiency (§16).

---

## 12. Search

| Entity | Searchable fields (present in schema) | Backing index |
|---|---|---|
| Orders | `order_number` (unique), by customer (join `profiles.full_name/email/phone`), status | `orders.order_number` unique; `idx_orders_*` |
| Customers | `full_name`, `email`, `phone` | `idx_profiles_email` (email); name/phone unindexed → §16 |
| Employees | `full_name`, `email` | as above |
| Promo codes | `code` | `uq_promo_codes_code` (lower(code)) |
| Catalog (services/bags/items) | `title`/`name`, `slug` | unique slug indexes |
| Activity logs | `action`, `entity_type`, `entity_id`, actor | `idx_activity_logs_*` |

**Note:** free-text search on customer name/phone has **no trigram/full-text index** today; add for scale (§16). Order search by customer requires a join or a view.

---

## 13. Filters

Standard filter sets per list screen (all fields exist in schema):

- **Orders:** status (enum), date range (`created_at`/`pickup_date`/`delivery_date`), assigned employee, has promo, unassigned only, min/max total, period (morning/afternoon).
- **Customers:** active/suspended (`is_active`), has orders, created date range, language.
- **Employees:** active/suspended, has assigned orders.
- **Promos:** active/inactive, discount type (flat/percent), currently-valid window, code search.
- **Banners:** active/inactive, currently-scheduled (within `starts_at`/`ends_at`), action type.
- **Catalog:** active/inactive, category (services), price range.
- **Notifications (per user):** read/unread (`is_read`), type_key, target_type.
- **Activity logs:** actor, actor_role, action, entity_type, date range.

---

## 14. Sorting & Pagination

**Sorting** (columns with indexes preferred): orders by `created_at` (default desc), `pickup_date`, `delivery_date`, `total`, `status`; customers/employees by `created_at`, `full_name`; catalog by `sort_order` then `title`; promos by `created_at`, `valid_to`; logs by `created_at` desc.

**Pagination:** Supabase `.range(from,to)` (offset) for admin lists; **keyset/cursor** pagination on `(created_at, id)` recommended for large, realtime-updating lists (orders, logs) to avoid drift (§16). Default page size 25; allow 25/50/100. Always show total count where cheap (RLS `count: 'exact'` or a count view).

---

## 15. Bulk Actions

Bulk actions the dashboard can offer by looping the existing single-item RPCs (no bulk RPC exists today — see §16 for a batch RPC recommendation):

| Bulk action | Mechanism | Guard |
|---|---|---|
| Bulk assign employee | loop `assign_employee` | admin |
| Bulk advance status | loop `update_order_status` (respects finalized/no-op guards) | admin/assigned |
| Bulk cancel | loop `update_order_status(... 'cancelled')` | admin |
| Bulk activate/deactivate catalog | multi-row update via RLS | admin |
| Bulk suspend/reactivate customers | multi-row `is_active` update | admin |
| Bulk broadcast (all active customers) | single `send_notification(user_id=null)` | admin |
| Bulk export (orders/customers/logs) | client-side CSV from paged reads | admin |

**Caveat:** looping RPCs is N round-trips and **not transactional across rows**; partial failure must be surfaced per-row. A transactional **batch RPC** is recommended (§16).

---

## 16. UI States (Loading / Empty / Error) — Global Requirements

Every data surface must define four states (detailed per screen in `ADMIN_SCREENS.md`). Global standard:

| State | When | Requirement |
|---|---|---|
| **Loading** | initial fetch / mutation in flight | Skeletons for tables & cards (not spinners) on first load; inline button spinners for mutations; keep prior data visible on refetch. |
| **Empty** | query returns 0 rows | Contextual empty state with icon, one-line explanation, and (where the role permits) a primary action (e.g. "Create promo code"). Distinguish *no data yet* from *no results for filters* (offer "Clear filters"). |
| **Error** | request fails / RLS denies / RPC returns `{ok:false}` | Show the RPC's safe `error.message` (envelope maps codes: `unauthenticated`→401, `forbidden`→403, `not_found`→404, `conflict`→409, `validation`→400). Provide Retry. Never expose raw Postgres errors. |
| **Success** | mutation resolves | Toast/inline confirmation; optimistic update reconciled with returned row; realtime will also reflect it. |
| **Forbidden** | role lacks permission | Hide/disable the control **and** handle server 403 defensively (RLS is the real gate). |

**RPC error envelope (authoritative).** All business RPCs return `{ok:true,data}` or `{ok:false,error:{code,message}}`; Edge Functions translate to `{success,data}` / `{success,error}` with the HTTP status above. The dashboard's API layer must parse this uniformly.

---

## 17. Non-Functional Requirements

| Area | Requirement | Basis |
|---|---|---|
| Security | All access via Supabase Auth JWT; RLS is the real authorization boundary; UI gating is convenience only. Sensitive ops go through RPCs, not raw table writes. | RLS + RPC design |
| Least privilege | Employee dashboard is a **restricted subset** (assigned orders only). | RLS |
| Auditability | Show `activity_logs`; rely on RPC-side logging (do not fabricate client logs). | append-only logs |
| Money integrity | Never compute/submit totals from the dashboard; display snapshots; change money **only** via catalog/settings/promo config. | server-authoritative pricing |
| Realtime | Orders & status events live-update; respect RLS filters. | Realtime §9 (arch doc) |
| i18n/RTL | App is bilingual EN/AR (Nunito/Cairo). Dashboard should support LTR at minimum; RTL recommended for parity. | design-system typography |
| Currency | Single currency from `app_settings.currency` (EGP); format money with it, don't hardcode `$`. | seed |
| Storage URLs | Image columns store **paths**, not URLs; build URLs via Storage SDK (`getPublicUrl`/`createSignedUrl`). | schema convention §8 |
| Accessibility | WCAG AA target for an internal tool (contrast, keyboard, focus, table semantics). | recommended |

---

## 18. Recommended Improvements (NOT in current backend)

These are **gaps** — desirable for a complete admin dashboard but **not supported by the schema/RPCs today**. Do not present them as working features; build only if the backend is extended.

1. **Strict order state machine** — enforce legal sequential transitions (e.g. block `pending → delivered`) and an allowed-transition map. Today only terminal-state and no-op guards exist.
2. **Manual order creation RPC** — `orders_insert` RLS lets an admin insert an order *header*, but there is no RPC to atomically create an order + items + pricing the way `create_order` does for customers. A dashboard "create order on behalf of customer" needs an admin `create_order_as` RPC.
3. **Order editing after placement** — no RPC to edit items/schedule/addresses post-creation (employees are explicitly blocked; admins can via raw update but it won't re-price). Add an admin re-quote/edit RPC.
4. **Payments** — no payment gateway, transactions, refunds, or settlement. Entire payment domain is out of scope; add `payments`/gateway integration if required.
5. **Refunds/credits** — no mechanism; depends on payments.
6. **Push notification dispatch** — `device_tokens` exists but nothing sends push; add an Edge Function to fan out to FCM/APNs.
7. **Distinct driver/courier model** — field work is done by generic employees; no driver profile, vehicle, route, or live location. Add if courier logistics are needed.
8. **Scheduling capacity / slots** — `schedule_slots` and per-slot limits are documentation-only; pickup/delivery use fixed morning/afternoon with no capacity control.
9. **Membership tier** — shown in app with **no earning rules or column**; define rules + storage before exposing in dashboard.
10. **Dashboard/reporting views** — add read-optimized SQL views or RPCs (`admin_dashboard_kpis`, time-in-status/SLA, promo performance) to avoid heavy client aggregation.
11. **Full-text/trigram search** — add indexes for customer name/phone and order cross-entity search at scale.
12. **Keyset pagination** for large realtime lists (orders, logs).
13. **Transactional bulk RPCs** — batch status/assign/suspend as a single atomic call with per-row results.
14. **Admin management of customer addresses/notifications-history UI** — reads exist; confirm product need before building write flows (admins *can* write addresses via RLS).
15. **Role-change & suspend as RPCs with logging** — role change currently via direct `profiles` update (guarded by triggers) but does **not** itself write an `activity_logs` row (unlike order/settings RPCs). Add `change_user_role`/`set_user_active` RPCs that log, for a complete audit trail. *(The `06_SUPABASE_ARCHITECTURE.md` roadmap lists a `change_user_role` Edge Function as intended but it is **not implemented**.)*

---

*End of ADMIN_REQUIREMENTS.md*
