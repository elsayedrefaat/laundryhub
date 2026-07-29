# DATABASE_MAPPING.md — Cleanzy Admin Dashboard

> **Source of truth.** Maps every admin screen (see `ADMIN_SCREENS.md`) to the concrete backend it touches: **Tables**, **Views**, **RPC / Edge Functions**, **Storage** buckets, **Realtime** channels, and the governing **RLS policies**. All names are verbatim from `supabase/migrations/*`, `supabase/functions/*`, and `lib/core/supabase/supabase_constants.dart`.
>
> **Views:** the project ships **no SQL views today** — every "View" cell that would need one is marked *(recommended view — §18)*. Do not assume a view exists.

---

## 0. Backend inventory (what exists)

**Tables (16):** `profiles`, `app_settings`, `service_categories`, `services`, `bag_options`, `special_items`, `addresses`, `promo_codes`, `orders`, `order_items`, `order_status_events`, `order_ratings`, `notifications`, `banners`, `device_tokens`, `activity_logs`.

**Enums (7):** `user_role`, `order_status`, `slot_period`, `order_item_kind`, `promo_discount_type`, `notification_target_type`, `banner_action_type`.

**RPCs / Edge Functions (public):** `validate_promo`, `create_order`, `assign_employee`, `update_order_status`, `complete_order`, `submit_order_rating`, `send_notification`, `update_app_settings`, `set_default_address`. *(Internal helpers `_err`, `_cart_subtotal`, `_validate_promo_amount` are revoked from clients.)*

**Edge Functions (HTTP wrappers, `supabase/functions/`):** `assign_employee`, `complete_order`, `create_order`, `send_notification`, `submit_order_rating`, `update_app_settings`, `update_order_status`, `validate_promo`. Each forwards the caller's JWT and returns `{success,data}` / `{success,error}`.

**Storage buckets (3):** `avatars` (private, owner+admin), `banners` (public read, admin write), `service-icons` (public read, admin write).

**Triggers of note:** `handle_new_user`, `sync_role_to_auth`, `enforce_profile_role_change`, `enforce_order_update_scope`, `set_updated_at` (all timestamped tables).

**Realtime:** recommended on `orders`, `order_status_events`, `notifications` (per `06_SUPABASE_ARCHITECTURE.md §9`); respects RLS.

---

## 1. Screen → Backend map

Legend: **RLS** cites the policy family (e.g. `orders_select`). RPC = SECURITY DEFINER function (usually via its Edge Function).

### Dashboard / Overview
| Aspect | Mapping |
|---|---|
| Tables | `orders`, `order_ratings`, `profiles`, `order_status_events`, `promo_codes` (reads) |
| Views | *(recommended: `admin_dashboard_kpis`, time-in-status — §18.10)* |
| RPC | none (aggregation reads) |
| Storage | none |
| Realtime | `orders`, `order_status_events` |
| RLS | `orders_select` (admin=all), `order_ratings_select`, `profiles_select` — all admin full-read |

### Orders — List
| Aspect | Mapping |
|---|---|
| Tables | `orders` (+ join `profiles` for customer name; `promo_codes` for code) |
| Views | *(recommended: `admin_orders` denormalized view w/ customer + employee names — §18.10)* |
| RPC | Bulk actions loop `assign_employee`, `update_order_status` |
| Storage | none |
| Realtime | `orders` |
| RLS | `orders_select` — admin: all; employee: `assigned_employee_id = auth.uid()` |
| Indexes | `idx_orders_status`, `idx_orders_user`, `idx_orders_assigned_employee`, `idx_orders_user_status_created`, unique `order_number` |

### Order — Detail
| Aspect | Mapping |
|---|---|
| Tables | `orders`, `order_items`, `order_status_events`, `order_ratings`, `addresses`, `profiles`, `promo_codes`, `activity_logs` |
| Views | *(optional detail view — recommended)* |
| RPC | `update_order_status`, `complete_order`, `assign_employee` |
| Storage | `avatars` (customer avatar, signed URL) |
| Realtime | `order_status_events` (filter `order_id`), `orders` |
| RLS | `orders_select`, `order_items_select`, `order_status_events_select`, `order_ratings_select`, `addresses_select`, `profiles_select` (all admin/assigned-scoped) |

### Assign Employee (dialog)
| Aspect | Mapping |
|---|---|
| Tables | `orders` (update `assigned_employee_id`), `profiles` (employee list), `activity_logs` (written by RPC) |
| RPC | **`assign_employee(p_order_id, p_employee_id)`** — admin/service_role; validates assignee role |
| RLS | RPC bypasses RLS; internal `is_admin()` check |
| Realtime | `orders` (row update propagates) |

### Update Status (dialog)
| Aspect | Mapping |
|---|---|
| Tables | `orders` (status, completed_at), `order_status_events` (insert), `notifications` (insert), `activity_logs` (insert) — all atomic |
| RPC | **`update_order_status(p_order_id, p_status, p_note)`**; **`complete_order(p_order_id, p_note)`** → delivered |
| RLS | RPC-internal: admin OR assigned employee; `enforce_order_update_scope` trigger backs raw updates |
| Realtime | `orders`, `order_status_events` |

### Customers — List
| Aspect | Mapping |
|---|---|
| Tables | `profiles` (role='customer'), aggregate `orders` for counts |
| Views | *(recommended: `admin_customers` with order counts — §18.10)* |
| RPC | Suspend/reactivate = `profiles` update *(recommended `set_user_active` RPC — §18.15)*; broadcast = `send_notification` |
| Storage | `avatars` |
| Realtime | none required |
| RLS | `profiles_select`/`profiles_update` (admin) |
| Indexes | `idx_profiles_role`, `idx_profiles_email`, `idx_profiles_active` |

### Customer — Detail
| Aspect | Mapping |
|---|---|
| Tables | `profiles`, `orders`, `addresses`, `order_ratings`, `notifications`, `activity_logs` |
| RPC | `send_notification` (to user); role change via `profiles` update (trigger-guarded) |
| Storage | `avatars` |
| RLS | `profiles_*`, `orders_select`, `addresses_select`, `order_ratings_select`, `notifications_select` (admin) |

### Employees — List / Detail / Roles
| Aspect | Mapping |
|---|---|
| Tables | `profiles` (role ∈ employee/admin/super_admin), `orders` (assigned workload) |
| RPC | Role change = `profiles.role` update → `enforce_profile_role_change` + `sync_role_to_auth` triggers. *(recommended `change_user_role` RPC that logs — §18.15)* |
| Storage | `avatars` |
| RLS | `profiles_select`/`profiles_update`; role authority enforced by trigger (super_admin for admin roles) |
| Realtime | `orders` (assigned workload, optional) |

### Catalog — Services & Categories
| Aspect | Mapping |
|---|---|
| Tables | `service_categories`, `services` |
| RPC | none — direct table CRUD under RLS |
| Storage | `service-icons` (admin write, public read) |
| RLS | `service_categories_*`, `services_*`: read `is_active OR is_admin()`; write `is_admin()` |
| Indexes | unique `slug`; `idx_services_category`, `idx_services_active`, `idx_service_categories_active` |

### Catalog — Bag Options
| Aspect | Mapping |
|---|---|
| Tables | `bag_options` |
| RPC | none (direct CRUD) |
| Storage | none |
| RLS | `bag_options_*`: read `is_active OR is_admin()`; write `is_admin()` |
| Constraints | `price >= 0` CHECK; unique `slug` |

### Catalog — Special Items
| Aspect | Mapping |
|---|---|
| Tables | `special_items` |
| RPC | none (direct CRUD) |
| RLS | `special_items_*`: read `is_active OR is_admin()`; write `is_admin()` |
| Constraints | `price >= 0`; unique `slug` |

### Promo Codes
| Aspect | Mapping |
|---|---|
| Tables | `promo_codes`; usage from `orders.promo_code_id` |
| Views | *(recommended: `admin_promo_usage` — §18.10)* |
| RPC | none for CRUD (direct under RLS). `validate_promo` is customer-facing, not admin CRUD. |
| RLS | `promo_codes_*`: **admin-only** for all ops (customers never read) |
| Constraints | unique `lower(code)`; `chk_promo_valid_window`; value/limit ≥ 0 CHECKs |

### Banners
| Aspect | Mapping |
|---|---|
| Tables | `banners` |
| RPC | none (direct CRUD) |
| Storage | `banners` (admin write, public read); `image_path` stores bucket path |
| RLS | `banners_*` table: admin full; others active+in-window. Storage `banners_read` (public), `banners_write_*` (admin) |
| Constraints | `chk_banners_schedule_window`; `idx_banners_active`, `idx_banners_schedule` |

### Notifications — Compose / Broadcast
| Aspect | Mapping |
|---|---|
| Tables | `notifications` (insert), `profiles` (recipient targeting), `activity_logs` |
| RPC | **`send_notification(p_user_id, p_type_key, p_title, p_description, p_target_type, p_target_id)`** — admin/service_role; broadcast when `p_user_id` null (active customers) |
| Storage | none |
| Realtime | `notifications` (customer side) |
| RLS | RPC-internal `is_admin()`; `notifications_insert` = admin |

### Settings — App Configuration
| Aspect | Mapping |
|---|---|
| Tables | `app_settings`, `activity_logs` |
| RPC | **`update_app_settings(p_key, p_value)`** — admin; sensitive keys (`tax_rate`,`currency`) super_admin |
| RLS | `app_settings_select` = any authenticated (`using(true)`); writes via RPC |
| Seed keys | `currency`, `shipping_fee`, `tax_rate`, `business_name`, `support_phone`, `support_email` |

### Activity Logs / Audit
| Aspect | Mapping |
|---|---|
| Tables | `activity_logs` (+ `profiles` for actor name) |
| RPC | none (read); entries written by other RPCs |
| RLS | `activity_logs_select` = `is_admin()`; insert staff-own; **no update/delete** |
| Indexes | `idx_activity_logs_actor`, `idx_activity_logs_entity` |

### Account / Profile (self)
| Aspect | Mapping |
|---|---|
| Tables | `profiles` (own row) |
| RPC | none (own update); password/2FA via Supabase Auth |
| Storage | `avatars` (own; path `<uid>/<file>`) |
| RLS | `profiles_update` (id = auth.uid()); storage `avatars_*` owner-scoped |

### Login / 403 / 404
| Aspect | Mapping |
|---|---|
| Auth | Supabase Auth (`auth.users`); role from JWT `app_metadata.role` |
| Tables | `profiles` (role check on entry) |
| RLS | helper fns `is_staff()`/`is_admin()` gate the app |

---

## 2. RPC quick reference (admin-relevant)

| RPC | Args | Authorized | Writes | Returns |
|---|---|---|---|---|
| `assign_employee` | order_id, employee_id | admin / service_role | `orders.assigned_employee_id`, `activity_logs` | order row |
| `update_order_status` | order_id, status, note? | admin OR assigned employee | `orders.status/completed_at`, `order_status_events`, `notifications`, `activity_logs` | order row |
| `complete_order` | order_id, note? | admin OR assigned employee | → delivered (as above) | order row |
| `send_notification` | user_id?, type_key?, title, description, target_type?, target_id? | admin / service_role | `notifications` (1 or N), `activity_logs` | `{recipients}` |
| `update_app_settings` | key, value | admin; sensitive → super_admin | `app_settings` (upsert), `activity_logs` | setting row |
| `set_default_address` | address_id | caller (self) | `addresses.is_default` | address |
| `validate_promo` | code, bag_slug?, special_items? | authenticated | none (read) | validity + discount + subtotal |
| `create_order` | pickup/delivery ids, service/bag slugs, items, dates/periods, promo? | authenticated (active) | `orders`+`order_items`+event+notification+log | order + items |
| `submit_order_rating` | order_id, stars, comment? | order's customer (delivered) | `order_ratings` (upsert) | rating |

> **Error envelope:** every RPC returns `{ok:true,data}` or `{ok:false,error:{code,message}}`; Edge Functions map to HTTP `{success,...}` with status: unauthenticated→401, forbidden→403, not_found→404, conflict→409, validation/other→400.

---

## 3. Storage mapping

| Bucket | Visibility | Written by (admin screens) | Read (URL) | Referenced column |
|---|---|---|---|---|
| `avatars` | private | Account (self), Customer detail (admin) | signed URL | `profiles.avatar_path` |
| `banners` | public read | Banners editor | public URL | `banners.image_path` |
| `service-icons` | public read | Services editor | public URL | `services.icon_key` (asset/icon key) |

**Convention:** DB stores **bucket-relative paths**, never URLs. Build URLs at render time (`getPublicUrl` / `createSignedUrl`).

---

## 4. Realtime mapping

| Channel (table) | Filter | Screens |
|---|---|---|
| `orders` | none (admin) / `assigned_employee_id=me` (employee) | Dashboard feed, Orders list, Order detail |
| `order_status_events` | `order_id=eq.<id>` | Order detail timeline |
| `notifications` | `user_id=me` | (customer app; admin optional for "recent sends") |

All realtime subscriptions **respect RLS** — filters must match the policy scope (admin sees all; employee sees assigned).

---

## 5. Views — status

**No views exist in the current schema.** Recommended views/RPCs to add for the dashboard (all in `ADMIN_REQUIREMENTS §18.10`):

| Recommended object | Purpose |
|---|---|
| `admin_dashboard_kpis` (view/RPC) | Pre-aggregated KPI tiles. |
| `admin_orders` (view) | Orders + customer name + employee name + promo code, for the list without N joins. |
| `admin_customers` (view) | Customers + order counts + last order. |
| `admin_promo_usage` (view) | Promo code + uses + revenue impact. |
| `order_time_in_status` (view/RPC) | SLA/duration between status events. |

Until added, the dashboard performs these as client-side joins/aggregations over the base tables (admin RLS permits full reads).

---

*End of DATABASE_MAPPING.md*
