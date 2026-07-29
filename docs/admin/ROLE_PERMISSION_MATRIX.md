# ROLE_PERMISSION_MATRIX.md — Cleanzy Admin Dashboard

> **Source of truth.** Permissions below are read directly from the RLS policies (`20260723130000_auth_security.sql`), the RPC authorization checks and triggers (`20260723140000_business_logic.sql`, `enforce_profile_role_change`, `enforce_order_update_scope`), and the storage policies. For every feature two columns are given:
> - **Current** — what the deployed backend enforces **today**.
> - **Recommended** — the target permission for the dashboard (may equal Current). Divergences are called out and cross-referenced to `ADMIN_REQUIREMENTS.md §18`.
>
> **Legend:** ✅ full · 🔵 scoped (conditional — see note) · 👁 read-only · ❌ none · ⚠️ possible via raw table access but no dedicated/logged RPC.
>
> **Roles:** **SA** = Super Admin (`super_admin`) · **A** = Admin (`admin`) · **E** = Employee (`employee`). Customer is out of dashboard scope and shown only where it clarifies a boundary.

---

## 1. Authorization model (how permissions are actually enforced)

| Mechanism | What it does |
|---|---|
| **JWT `app_metadata.role`** | The role is mirrored into the token; helper SQL fns read it: `app_role()`, `is_admin()` = admin∨super_admin, `is_staff()` = employee∨admin∨super_admin, `is_super_admin()`, `is_service_role()`. |
| **RLS policies** | Per-table SELECT/INSERT/UPDATE/DELETE predicates. The **real** authorization boundary. |
| **`security definer` RPCs** | Sensitive ops (order status, assign, promo validate, notifications, settings) bypass RLS and re-check the role internally. |
| **Triggers** | `enforce_profile_role_change` (role-change authority), `enforce_order_update_scope` (employee status-only), `sync_role_to_auth`, `handle_new_user`. |
| **service_role** | Edge Functions run with the caller's JWT (not service_role) for these RPCs, so the caller's real role/uid applies. `is_service_role()` branches exist for trusted server contexts. |

**Key principle:** UI gating is a convenience; the dashboard must assume every action can be independently rejected by RLS/RPC and handle 401/403/404/409 defensively.

---

## 2. Master Permission Matrix (by feature)

### 2.1 Orders

| Feature | SA (cur) | A (cur) | E (cur) | SA (rec) | A (rec) | E (rec) | Notes / Source |
|---|---|---|---|---|---|---|---|
| View all orders | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `orders_select`: admin sees all; employee sees only assigned. |
| View assigned orders | ✅ | ✅ | 🔵 | ✅ | ✅ | 🔵 | Employee: `assigned_employee_id = auth.uid()`. |
| View order detail (items, timeline, rating, addresses, customer) | ✅ | ✅ | 🔵 | ✅ | ✅ | 🔵 | Employee limited to assigned order + its customer/addresses. |
| Advance status | ✅ | ✅ | 🔵 | ✅ | ✅ | 🔵 | `update_order_status`: admin any order; employee only assigned. |
| Mark delivered / complete | ✅ | ✅ | 🔵 | ✅ | ✅ | 🔵 | `complete_order` → delegates to update_order_status. |
| Cancel order | ✅ | ✅ | 🔵 | ✅ | ✅ | 🔵→❌ | Cur: assigned employee *can* set `cancelled`. **Rec:** restrict cancel to admin (business decision) — §18. |
| Assign / reassign employee | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `assign_employee`: admin/service_role only. |
| Edit money / schedule / addresses on an order | ⚠️ | ⚠️ | ❌ | 🔵 | 🔵 | ❌ | Employee hard-blocked by `enforce_order_update_scope`. Admin *can* raw-update but **it won't re-price**. Rec: admin edit via a re-quote RPC — §18.2/18.3. |
| Create order manually (on behalf of customer) | ⚠️ | ⚠️ | ❌ | 🔵 | 🔵 | ❌ | `orders_insert` allows admin header insert, but no atomic priced-create RPC. Rec: `create_order_as` RPC — §18.2. |
| Delete order | ✅ | ✅ | ❌ | ❌ | ❌ | ❌ | `orders_delete` = admin. **Rec:** never hard-delete; cancel instead (audit/integrity). |

### 2.2 Order timeline events (`order_status_events`)

| Feature | SA | A | E | Notes / Source |
|---|---|---|---|---|
| Read events of visible order | ✅ | ✅ | 🔵 | `order_status_events_select`. Employee: assigned order only. |
| Insert event | ✅ | ✅ | 🔵 | Insert requires `created_by = auth.uid()` **and** (admin **or** assigned employee). Normally written by `update_order_status`. |
| Update/delete event | ❌ | ❌ | ❌ | Immutable history — no update/delete policy exists (append-only). |

### 2.3 Customers (`profiles` where role=customer)

| Feature | SA (cur) | A (cur) | E (cur) | SA (rec) | A (rec) | E (rec) | Notes / Source |
|---|---|---|---|---|---|---|---|
| List/search customers | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `profiles_select`: admin all. Employee only customers on assigned orders (🔵 read). |
| View customer of assigned order | ✅ | ✅ | 🔵 | ✅ | ✅ | 🔵 | Employee scoped clause. |
| Edit customer profile fields | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `profiles_update`: admin. |
| Suspend / reactivate (`is_active`) | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | Via `profiles_update`. **Rec:** wrap in `set_user_active` RPC that logs — §18.15. |
| Change customer role → employee | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `enforce_profile_role_change`: any role change needs admin-level actor; customer↔employee allowed for admin. |
| Delete customer | ⚠️ | ⚠️ | ❌ | ❌ | ❌ | ❌ | Hard delete blocked by `orders on delete restrict` if any orders. Use suspend. |

### 2.4 Employees / Staff (`profiles` where role in employee/admin/super_admin)

| Feature | SA (cur) | A (cur) | E (cur) | SA (rec) | A (rec) | E (rec) | Notes / Source |
|---|---|---|---|---|---|---|---|
| List employees | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `profiles_select` (admin). |
| View employee workload (assigned orders) | ✅ | ✅ | ❌ | ✅ | ✅ | 👁(self) | `orders.assigned_employee_id`. Rec: employee sees own workload. |
| Promote customer → employee | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | Admin allowed (non-admin target). |
| Demote employee → customer | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | Admin allowed (target not admin-level). |
| Promote to **admin** / demote an admin | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ | **super_admin only** — `enforce_profile_role_change` raises otherwise. |
| Promote/demote **super_admin** | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ | super_admin only. |
| Suspend/reactivate employee | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `is_active` via `profiles_update`. **Rec:** admin cannot suspend a super_admin — add guard (§18.15). |

### 2.5 Catalog — service_categories / services / bag_options / special_items

| Feature | SA (cur) | A (cur) | E (cur) | SA (rec) | A (rec) | E (rec) | Notes / Source |
|---|---|---|---|---|---|---|---|
| Read active catalog | ✅ | ✅ | ✅ | ✅ | ✅ | ✅ | `*_select`: `is_active or is_admin()`. Employees/customers see active only. |
| Read inactive catalog | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | Admin-only via `is_admin()`. |
| Create / update / delete catalog | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `*_insert/update/delete`: `is_admin()`. |
| Upload service-icon image | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | Storage `service-icons` write = `is_admin()`. |

### 2.6 Promo codes (`promo_codes`)

| Feature | SA (cur) | A (cur) | E (cur) | SA (rec) | A (rec) | E (rec) | Notes / Source |
|---|---|---|---|---|---|---|---|
| Read promo codes | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `promo_codes_select`: `is_admin()`. Customers never read (validation is server-side). |
| Create / update / delete promo | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | admin. |
| View promo usage (redemptions) | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | Derived from `orders.promo_code_id`. |

### 2.7 Banners (`banners`)

| Feature | SA (cur) | A (cur) | E (cur) | SA (rec) | A (rec) | E (rec) | Notes / Source |
|---|---|---|---|---|---|---|---|
| Read banners (all incl. inactive) | ✅ | ✅ | 🔵 | ✅ | ✅ | ❌ | `banners_select`: admin all; others only active & in-window. Employee has no banner need. |
| Create / update / delete banner | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | admin. |
| Upload banner image | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | Storage `banners` write = `is_admin()`; public read. |

### 2.8 Notifications (`notifications`, `send_notification`)

| Feature | SA (cur) | A (cur) | E (cur) | SA (rec) | A (rec) | E (rec) | Notes / Source |
|---|---|---|---|---|---|---|---|
| Read any user's notifications | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `notifications_select`: own or `is_admin()`. |
| Send to a single user | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `send_notification` (admin/service_role). |
| Broadcast to all active customers | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `send_notification(user_id=null)`. |
| Delete a notification | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `notifications_delete`: owner or admin. |
| Push dispatch | ❌ | ❌ | ❌ | 🔵 | 🔵 | ❌ | No push sender exists — §18.6. |

### 2.9 App settings (`app_settings`, `update_app_settings`)

| Setting | SA (cur) | A (cur) | E (cur) | SA (rec) | A (rec) | E (rec) | Notes / Source |
|---|---|---|---|---|---|---|---|
| Read settings | ✅ | ✅ | ✅* | ✅ | ✅ | ❌ | `app_settings_select`: `using(true)` — **any authenticated** can read. *Employee technically can read; dashboard need = admin. |
| Update **non-sensitive** (`shipping_fee`, `business_name`, `support_phone`, `support_email`, …) | ✅ | ✅ | ❌ | ✅ | ✅ | ❌ | `update_app_settings`: `is_admin()`. |
| Update **sensitive** (`tax_rate`, `currency`) | ✅ | ❌ | ❌ | ✅ | ❌ | ❌ | **super_admin only** — RPC raises `forbidden` otherwise. |

### 2.10 Addresses (`addresses`)

| Feature | SA (cur) | A (cur) | E (cur) | Notes / Source |
|---|---|---|---|---|
| Read any address | ✅ | ✅ | 🔵 | `addresses_select`: admin all; employee only addresses on assigned orders. |
| Create/update/delete a user's address | ✅ | ✅ | ❌ | admin (or the owner). Soft delete via `deleted_at`. |
| Set default address | ⚠️ | ⚠️ | ❌ | `set_default_address` RPC keys off `auth.uid()` — it acts on the **caller's** addresses, so admins can't set a *customer's* default through it. Admin-on-behalf is a gap. |

### 2.11 Activity logs (`activity_logs`)

| Feature | SA (cur) | A (cur) | E (cur) | Notes / Source |
|---|---|---|---|---|
| Read logs | ✅ | ✅ | ❌ | `activity_logs_select`: `is_admin()`. |
| Insert log | ✅ | ✅ | 🔵 | Insert allowed for staff where `actor_id = auth.uid()` (normally written inside RPCs). |
| Update / delete log | ❌ | ❌ | ❌ | Append-only; no policy. |

### 2.12 Device tokens (`device_tokens`)

| Feature | SA | A | E | Notes / Source |
|---|---|---|---|---|
| Read/write any user's tokens | ❌ | ❌ | ❌ | Owner-only CRUD (`user_id = auth.uid()`). Not an admin surface. |

---

## 3. Role capability summary (at a glance)

| Domain | Super Admin | Admin | Employee |
|---|---|---|---|
| Orders (all) | Full | Full | Assigned only, status-only |
| Assign employees | ✅ | ✅ | ❌ |
| Customers | Full manage | Full manage | Read (assigned orders only) |
| Employees | Full + admin roles | Manage employees (not admins) | ❌ |
| Admin/super_admin roles | ✅ (sole authority) | ❌ | ❌ |
| Catalog | Full | Full | Read active |
| Promos | Full | Full | ❌ |
| Banners | Full | Full | ❌ |
| Notifications send/broadcast | ✅ | ✅ | ❌ |
| Settings (non-sensitive) | ✅ | ✅ | ❌ |
| Settings (tax_rate, currency) | ✅ | ❌ | ❌ |
| Activity logs | Read | Read | ❌ |

---

## 4. Notable current-vs-recommended divergences

| # | Divergence | Current | Recommended | Ref |
|---|---|---|---|---|
| D1 | **Any authenticated user can read `app_settings`** (`using(true)`), including tax_rate/currency. | Broad read | Keep (values are non-secret), but dashboard should only *edit* per role. Consider restricting sensitive-key **read** if business treats rates as confidential. | 2.9 |
| D2 | **Assigned employee can cancel an order.** | Allowed | Consider limiting cancellation to admin; employees advance forward only. | 2.1 |
| D3 | **Role change & suspend are raw `profiles` updates** — guarded by triggers but **do not write `activity_logs`** (unlike order/settings RPCs). | Not logged | Add `change_user_role` / `set_user_active` RPCs that log to `activity_logs`. | §18.15 |
| D4 | **Admin cannot set a customer's default address** — `set_default_address` uses `auth.uid()`. | Self-only | Add admin-on-behalf variant if needed. | 2.10 |
| D5 | **Admin can hard-delete orders** (`orders_delete`). | Allowed | Disable in UI; prefer cancel to preserve audit/financial history. | 2.1 |
| D6 | **Admin manual order create** lacks a priced RPC. | Header insert only | Add `create_order_as` for atomic, priced admin creation. | §18.2 |
| D7 | **No guard preventing an admin from suspending/demoting a super_admin** at the `is_active` level (role demotion *is* blocked). | Partial | Add explicit guard so admins can't disable super_admins. | 2.4 |

*(All §18 references are to `ADMIN_REQUIREMENTS.md §18 Recommended Improvements`.)*

---

*End of ROLE_PERMISSION_MATRIX.md*
