# ADMIN_SCREENS.md — Cleanzy Admin Dashboard

> **Source of truth.** Every screen maps to entities, RPCs, and RLS that already exist (see `DATABASE_MAPPING.md`). Screens that would require backend not yet built are flagged **(needs backend — see ADMIN_REQUIREMENTS §18)**. "Users allowed" uses **SA** = Super Admin, **A** = Admin, **E** = Employee.
>
> Each screen specifies: Purpose · Users · Components (tables/cards/forms/filters/dialogs/drawers) · Actions · Empty / Loading / Error / Success states.

---

## Screen index

| # | Screen | Route (suggested) | Users |
|---|---|---|---|
| 0 | Login | `/login` | SA · A · E |
| 1 | Dashboard / Overview | `/` | SA · A (E: reduced) |
| 2 | Orders — List | `/orders` | SA · A · E(assigned) |
| 3 | Order — Detail | `/orders/:id` | SA · A · E(assigned) |
| 4 | Orders — Assign employee (dialog) | modal | SA · A |
| 5 | Orders — Update status (dialog) | modal | SA · A · E(assigned) |
| 6 | Customers — List | `/customers` | SA · A |
| 7 | Customer — Detail | `/customers/:id` | SA · A |
| 8 | Employees — List | `/employees` | SA · A |
| 9 | Employee — Detail | `/employees/:id` | SA · A |
| 10 | Roles & access (promote/suspend) | `/employees` (drawer) | SA (A limited) |
| 11 | Catalog — Services & Categories | `/catalog/services` | SA · A |
| 12 | Catalog — Bag options | `/catalog/bags` | SA · A |
| 13 | Catalog — Special items | `/catalog/special-items` | SA · A |
| 14 | Promo codes — List + Editor | `/promos` | SA · A |
| 15 | Banners — List + Editor | `/banners` | SA · A |
| 16 | Notifications — Compose / Broadcast | `/notifications` | SA · A |
| 17 | Settings — App configuration | `/settings` | SA · A (sensitive: SA) |
| 18 | Activity logs / Audit | `/activity` | SA · A |
| 19 | Account / Profile (self) | `/account` | SA · A · E |
| 20 | Not-authorized / 403 | `*` | all |

---

## 0. Login

- **Purpose:** Authenticate staff via Supabase Auth; gate entry to `is_staff()` roles.
- **Users:** SA · A · E. (Customers who authenticate are rejected from the dashboard.)
- **Components:** Auth card; **form** (email, password, "remember me"), "Forgot password" link, submit button. Optional SSO buttons if configured.
- **Actions:** Sign in · Forgot password (Supabase reset email).
- **Empty:** n/a.
- **Loading:** button spinner during sign-in.
- **Error:** invalid credentials → inline message; authenticated but non-staff role → "This account doesn't have dashboard access." (sign out).
- **Success:** redirect to Dashboard (role-appropriate landing; E → Orders assigned).

---

## 1. Dashboard / Overview

- **Purpose:** At-a-glance operational health + live feed.
- **Users:** SA · A full. E sees a reduced version (their assigned workload only) or is routed straight to Orders.
- **Components:**
  - **KPI cards** (grid): Active orders · Pending confirmation · Out for delivery · Delivered today · Unassigned orders · Revenue (period) · Avg order value · Avg rating · Active customers. *(All derivable; a `admin_dashboard_kpis` view is recommended — §18.10.)*
  - **Chart cards:** Orders over time (line), Orders by status (donut/bar), Revenue trend (line), Rating distribution (bar).
  - **Table:** "Needs attention" — unassigned/pending orders (compact).
  - **Live feed / activity stream card:** recent status changes (Realtime `orders`/`order_status_events`).
  - **Filters:** global date-range selector; (optional) employee filter.
- **Actions:** Click KPI → filtered Orders list · Click order row → Order detail · Change date range.
- **Empty:** fresh system → "No orders yet" with illustration; charts show zero-baseline.
- **Loading:** KPI + chart **skeletons**; table skeleton rows.
- **Error:** per-card error with Retry (a failed KPI shouldn't blank the page).
- **Success:** live tiles update via realtime; date-range change re-queries.

---

## 2. Orders — List

- **Purpose:** Primary ops queue: find, filter, and act on orders.
- **Users:** SA · A (all orders) · E (only `assigned_employee_id = me`).
- **Components:**
  - **Data table** columns: Order # · Customer (name) · Status (badge) · Total (currency) · Pickup date/period · Delivery date/period · Assigned employee · Created · row actions (⋯).
  - **Status filter tabs / segmented control**: All · Pending · Confirmed · Pickup Scheduled · Picked Up · In Progress · Out for Delivery · Delivered · Cancelled.
  - **Filters (drawer/bar):** date range (created/pickup/delivery), assigned employee, unassigned-only, has-promo, total min/max, period.
  - **Search:** by order number / customer.
  - **Sort:** created (default desc), pickup_date, delivery_date, total, status.
  - **Pagination:** page size 25/50/100; total count.
  - **Bulk toolbar** (row selection): Assign employee · Advance status · Cancel · Export CSV. *(Loops single RPCs — surface per-row results; §15/§18.13.)*
- **Actions:** Open detail · Quick status update (dialog #5) · Assign (dialog #4) · Bulk actions · Export.
- **Empty:** no orders → "No orders match" vs "No orders yet"; E with none assigned → "No orders assigned to you yet."
- **Loading:** table skeleton; keep prior rows on refetch.
- **Error:** banner + Retry; 403 for E on out-of-scope row.
- **Success:** row reflects new status/assignee (optimistic + realtime reconcile); toast.

---

## 3. Order — Detail

- **Purpose:** Full order record and the actions to fulfil it.
- **Users:** SA · A (any) · E (assigned only; read customer/addresses of that order).
- **Components:**
  - **Header card:** order number, status badge, created, `completed_at`, currency, carrier_label, eta_label.
  - **Customer card:** name, email, phone (from `profiles`); link to customer detail (A/SA).
  - **Addresses card:** pickup + delivery (`addresses`).
  - **Schedule card:** pickup date/period, delivery date/period.
  - **Items table:** kind · label · unit_price · qty · line_total (`order_items`).
  - **Price breakdown card (read-only):** subtotal, shipping_fee, tax_amount, discount_amount (+ promo code), **total**. *(Never editable here — money is server-snapshotted, BR-2.)*
  - **Timeline component:** ordered `order_status_events` (status, note, author, time) — vertical stepper; live via Realtime.
  - **Rating card:** stars + comment if `order_ratings` exists (read-only).
  - **Assignment card:** current assigned employee + "Assign/Reassign" (A/SA).
  - **Activity mini-log:** related `activity_logs` entries (A/SA).
- **Actions:** Update status (dialog #5) · Complete/Mark delivered · Cancel · Assign/reassign (dialog #4) · (A/SA) view customer. Edit money/schedule **disabled** (needs backend — §18.3).
- **Empty:** order not found → 404 state; no timeline events → "No timeline events yet" (rare — create writes one).
- **Loading:** detail skeleton (cards + timeline).
- **Error:** 404 not found; 403 (E on unassigned) → "You don't have access to this order."; RPC conflict (finalized) surfaced on action.
- **Success:** status/assignment update reflected inline + timeline appends + toast.

---

## 4. Assign Employee (dialog)

- **Purpose:** Set/replace `assigned_employee_id` via `assign_employee` RPC.
- **Users:** SA · A.
- **Components:** **Dialog** with searchable employee **select** (role ∈ employee/admin/super_admin), optional note; current assignee shown; confirm/cancel.
- **Actions:** Assign · Cancel.
- **Empty:** no employees exist → "No employees to assign — add one first" (link to Employees).
- **Loading:** confirm spinner.
- **Error:** RPC `validation` ("Assignee must be an employee"), `not_found`, `forbidden` → inline.
- **Success:** dialog closes, order shows new assignee, toast, activity logged (RPC).

---

## 5. Update Status (dialog)

- **Purpose:** Advance status via `update_order_status` (or `complete_order`).
- **Users:** SA · A (any) · E (assigned).
- **Components:** **Dialog**: current status (badge) → **status select** (valid targets), **note** textarea, confirm. Show warning when selecting `cancelled` (irreversible) and `delivered` (irreversible, stamps completion).
- **Actions:** Update · Cancel.
- **Empty:** n/a.
- **Loading:** confirm spinner.
- **Error:** `conflict` ("already finalized"), `validation` ("already in this status" / unknown status), `forbidden` → inline.
- **Success:** close, badge updates, timeline appends, customer notification sent (RPC), toast.

---

## 6. Customers — List

- **Purpose:** Find and manage customers.
- **Users:** SA · A.
- **Components:**
  - **Table:** name · email · phone · phone_verified · status (active/suspended) · language · created · orders count* · ⋯. *(orders count derived — join/aggregate.)*
  - **Filters:** active/suspended, has-orders, created range, language.
  - **Search:** name / email / phone *(name/phone unindexed — §12/§18.11)*.
  - **Sort:** created, full_name.
  - **Pagination.**
  - **Bulk toolbar:** Suspend · Reactivate · Broadcast to selected*. *(broadcast-to-selected loops single-send.)*
- **Actions:** Open detail · Suspend/reactivate · Send notification.
- **Empty:** "No customers yet" / "No results — clear filters".
- **Loading:** table skeleton.
- **Error:** banner + Retry.
- **Success:** row status flips; toast.

---

## 7. Customer — Detail

- **Purpose:** 360° view of one customer.
- **Users:** SA · A.
- **Components:**
  - **Profile header card:** name, avatar (from `avatars` bucket via signed URL), email, phone (+verified), status toggle, language, member since.
  - **Editable form (drawer):** full_name, email, phone, notifications_enabled, language. *(role/is_active handled via explicit controls.)*
  - **Tabs:** Orders (table, reuses order list scoped to user) · Addresses (cards, `addresses`) · Ratings (`order_ratings`) · Notifications (`notifications` for user) · Activity (logs where entity=this user).
  - **Actions row:** Suspend/Reactivate · Send notification (dialog #16 pre-filled) · Promote to employee (drawer #10).
- **Empty:** no orders/addresses/ratings → contextual empty per tab.
- **Loading:** header + tab skeletons.
- **Error:** 404; per-tab error + Retry.
- **Success:** edits saved toast; status/role change reflected.

---

## 8. Employees — List

- **Purpose:** Manage staff and see workload.
- **Users:** SA · A.
- **Components:**
  - **Table:** name · email · role (badge: Employee/Admin/Super Admin) · status · assigned active orders (count) · delivered (count) · created · ⋯.
  - **Filters:** role, active/suspended, has-assigned.
  - **Search:** name/email.
  - **Sort:** created, full_name, workload.
  - **Actions:** Add employee (promote existing customer — drawer #10) · Open detail.
- **Empty:** "No employees yet — promote a customer."
- **Loading:** skeleton.
- **Error:** banner + Retry.
- **Success:** new/updated staff row; toast.

---

## 9. Employee — Detail

- **Purpose:** One staff member's profile + workload + access.
- **Users:** SA · A (A cannot alter admin-level roles).
- **Components:** Profile header; **Assigned orders table** (active + history); role & access panel (drawer #10); suspend/reactivate toggle.
- **Actions:** Reassign their orders · Change role (role rules apply) · Suspend/reactivate.
- **Empty:** "No orders assigned."
- **Loading:** skeleton.
- **Error:** 403 when A attempts admin-role change → "Only a Super Admin can change admin roles."
- **Success:** role/status change toast; note "takes effect on the user's next sign-in/token refresh" (BR-19).

---

## 10. Roles & Access (drawer)

- **Purpose:** Promote/demote and suspend, honoring role authority (BR-18).
- **Users:** SA (full: manage admin/super_admin) · A (customer↔employee only).
- **Components:** **Drawer/form:** current role, **role select** (options gated by actor's authority), reason/note, confirm. Suspend toggle. Clear warning text about who can grant admin.
- **Actions:** Apply role change · Suspend/reactivate.
- **Empty:** n/a.
- **Loading:** confirm spinner.
- **Error:** trigger raises "Only super_admin can promote or demote admin roles" / "Insufficient privilege" → inline map to friendly copy.
- **Success:** role updated, JWT re-syncs on next refresh (BR-19); toast. *(Rec: log via RPC — §18.15.)*

---

## 11. Catalog — Services & Categories

- **Purpose:** Manage `service_categories` and `services`.
- **Users:** SA · A.
- **Components:**
  - **Two-pane / tabs:** Categories list (name, slug, sort, active) + Services table (title, subtitle, category, icon_key, slug, sort, active).
  - **Editor form (drawer/dialog):** service — title, subtitle, slug, category select, icon_key (+ **image upload** to `service-icons`), is_active, sort_order; category — name, slug, sort, active.
  - **Filters:** active/inactive, category.
  - **Toggle:** activate/deactivate (soft — sets `is_active`).
  - **Reorder:** drag or sort_order field.
- **Actions:** Create · Edit · Activate/Deactivate · Delete (hard delete allowed by RLS; warn — used by orders via slug snapshot so safe historically).
- **Empty:** seeded with 4 services / 4 categories; "No services" only if all deleted.
- **Loading:** table skeleton.
- **Error:** unique-slug violation → "Slug already in use"; banner + Retry.
- **Success:** row upserted; toast; (catalog change flows to app).

---

## 12. Catalog — Bag Options

- **Purpose:** Manage `bag_options`.
- **Users:** SA · A.
- **Components:** **Table:** title · subtitle · price (currency) · most-popular badge · sort · active. **Editor form:** slug, title, subtitle, price, is_most_popular, is_active, sort_order.
- **Actions:** Create · Edit · Toggle active/most-popular · Delete.
- **Empty:** seeded (Small/Medium/Large).
- **Loading / Error / Success:** as §11 (unique slug, price ≥ 0 CHECK → "Price must be ≥ 0").

---

## 13. Catalog — Special Items

- **Purpose:** Manage `special_items`.
- **Users:** SA · A.
- **Components:** **Table:** name · price · sort · active. **Editor form:** slug, name, price, is_active, sort_order.
- **Actions:** Create · Edit · Toggle active · Delete.
- **Empty:** seeded set.
- **Loading / Error / Success:** as §12.

---

## 14. Promo Codes — List + Editor

- **Purpose:** Manage `promo_codes`.
- **Users:** SA · A.
- **Components:**
  - **Table:** code · type (flat/percent) · value · valid_from/to · usage_limit · per_user_limit · min_order_value · active · uses-so-far*. *(uses derived from `orders.promo_code_id`.)*
  - **Editor form (drawer):** code, discount_type (flat/percent), discount_value, valid window (from/to), usage_limit, per_user_limit, min_order_value, is_active. Live helper: "10% off, min order 100".
  - **Filters:** active/inactive, type, currently-valid.
  - **Search:** code.
- **Actions:** Create · Edit · Activate/Deactivate · Delete.
- **Empty:** seeded (WELCOME10, SAVE20, FREEDELIVERY, SUMMER15).
- **Loading:** skeleton.
- **Error:** duplicate code (case-insensitive) → "Code already exists"; invalid window (`valid_to > valid_from` CHECK) → inline.
- **Success:** upserted row; toast.

---

## 15. Banners — List + Editor

- **Purpose:** Manage `banners` (home marketing).
- **Users:** SA · A.
- **Components:**
  - **Card grid / table:** thumbnail (from `banners` bucket), title, subtitle, action_type/target, schedule window, active, sort.
  - **Editor form (drawer):** title, subtitle, **image upload** (→ `banners` storage; store path), action_type (order/promo/url/none) + action_target, starts_at/ends_at, is_active, sort_order. Live **preview** card.
  - **Filters:** active/inactive, currently-scheduled, action_type.
- **Actions:** Create · Edit · Reorder · Activate/Deactivate · Delete.
- **Empty:** seeded (5 banners).
- **Loading:** grid skeleton; image upload progress.
- **Error:** schedule window CHECK (`ends_at > starts_at`); upload failure → Retry.
- **Success:** preview reflects; toast.

---

## 16. Notifications — Compose / Broadcast

- **Purpose:** Send via `send_notification` (single or broadcast).
- **Users:** SA · A.
- **Components:**
  - **Compose form:** recipient mode (Single user / **Broadcast to all active customers**), user picker (when single), type_key (delivery/delivered/offer), title (required), description (required), target_type (order/promo/banner/none) + target_id.
  - **Preview card** (mobile notification look).
  - **Recent sends table** (from `notifications` / `activity_logs` `notification.sent`).
- **Actions:** Send · Preview · (confirm dialog for broadcast showing estimated recipient count).
- **Empty:** no recent sends → "No notifications sent yet."
- **Loading:** send spinner.
- **Error:** `validation` ("Title and description are required", invalid target_type), `forbidden` → inline.
- **Success:** toast "Sent to N recipients" (RPC returns `recipients`); appended to recent list.

---

## 17. Settings — App Configuration

- **Purpose:** View/edit `app_settings` via `update_app_settings`.
- **Users:** SA · A. **Sensitive keys (`tax_rate`, `currency`) editable by SA only.**
- **Components:**
  - **Grouped settings form:** Business (`business_name`, `support_phone`, `support_email`), Fulfilment (`shipping_fee`), **Financial (sensitive)** (`tax_rate`, `currency`) — visibly locked for Admin with tooltip "Super Admin only".
  - Each field shows current value, description, last `updated_by`/`updated_at`.
  - Generic key/value fallback for future keys (jsonb-aware editor).
- **Actions:** Save (per key) · Reset.
- **Empty:** seeded; unknown key → add via advanced editor.
- **Loading:** field-level save spinner.
- **Error:** `forbidden` on sensitive key by Admin → "Only a Super Admin can change tax rate/currency."; validation.
- **Success:** value persisted; toast; activity logged (RPC).

---

## 18. Activity Logs / Audit

- **Purpose:** Review append-only `activity_logs`.
- **Users:** SA · A.
- **Components:**
  - **Table:** time · actor (name + role snapshot) · action · entity_type · entity_id (link) · metadata (expandable JSON).
  - **Filters:** actor, actor_role, action, entity_type, date range.
  - **Search:** action/entity_id.
  - **Pagination** (keyset recommended for volume — §18.12).
  - **Export CSV.**
- **Actions:** Filter · Open linked entity · Export. **No edit/delete** (immutable).
- **Empty:** "No activity in this range."
- **Loading:** skeleton.
- **Error:** banner + Retry.
- **Success:** n/a (read-only).

---

## 19. Account / Profile (self)

- **Purpose:** The signed-in staff member's own profile & preferences.
- **Users:** SA · A · E.
- **Components:** Profile card (name, email, role badge, avatar upload → `avatars`), preference toggles (notifications_enabled, language), security (password change via Supabase Auth, 2FA flag), logout.
- **Actions:** Update profile · Upload avatar · Change password (Supabase) · Toggle 2FA · Logout.
- **Empty:** n/a.
- **Loading:** save spinner.
- **Error:** validation; upload failure.
- **Success:** toast.

---

## 20. Not-Authorized / 403 & 404

- **Purpose:** Graceful handling when RLS/RPC denies or a record is missing.
- **Users:** all.
- **Components:** Full-page state — icon, message, primary action (Back to dashboard / Sign out).
- **States:** 403 forbidden (role scope), 404 not found (order/customer id), 401 (session expired → re-login).
- **Note:** Because RLS is the real gate, these must be handled even when the UI *thought* the action was allowed.

---

## Cross-cutting screen requirements

| Concern | Requirement |
|---|---|
| **Layout** | Persistent left nav (role-filtered), top bar (search, notifications, account), content area with page header + actions. E sees a trimmed nav (Orders, Account). |
| **Money** | Always format with `app_settings.currency` (EGP); never hardcode `$`. Read-only everywhere except catalog/promo/settings. |
| **Images** | Resolve `*_path` via Storage SDK (public URL for banners/service-icons; signed URL for avatars). |
| **Realtime** | Orders list, Order detail timeline, Dashboard feed subscribe to `orders`/`order_status_events` (RLS-filtered). |
| **Optimistic UI** | Mutations update immediately, reconcile with returned row / realtime, roll back on error. |
| **Empty vs. filtered-empty** | Every list distinguishes "no data yet" from "no results for current filters" (+ Clear filters). |
| **Error copy** | Surface RPC `error.message` (already user-safe); map codes to tone; always offer Retry. |

---

*End of ADMIN_SCREENS.md*
