# DESIGN_HANDOFF.md — Cleanzy Admin Dashboard (Design Brief for Claude Design)

> **What this is.** A complete design brief to generate the **Cleanzy Admin Dashboard** (React, web). It packages the product context, users, screens, states, component inventory, and the **exact design tokens** already used by the Cleanzy mobile app so the dashboard is visually on-brand.
>
> **Companion docs (read together):** `ADMIN_REQUIREMENTS.md` (what & why), `ROLE_PERMISSION_MATRIX.md` (who), `ADMIN_SCREENS.md` (each screen + states), `DATABASE_MAPPING.md` (data), `ADMIN_COMPONENT_INVENTORY.md` (components).
>
> **Hard rules for design:** (1) Money is **read-only** everywhere except catalog/promo/settings — never design an "edit total" or "process payment/refund" UI (no payment backend exists). (2) Employee is a **restricted** experience (assigned orders + status only). (3) Sensitive settings (`tax_rate`, `currency`) are **Super Admin only** — design a visible locked state for Admin. (4) Respect all four UI states on every data surface.

---

## 1. Product one-liner

Cleanzy is a laundry pickup–clean–delivery service. This dashboard is the **internal back office** for Super Admins, Admins, and Employees to fulfil orders, manage the catalog/promos/banners, message customers, configure pricing, and audit activity — on top of an existing Supabase backend with server-authoritative pricing.

## 2. Target users & tone

| User | Context | Design implication |
|---|---|---|
| **Super Admin** | Owner/operator; full control incl. roles & financial settings. | Full nav; unlocked financial settings; role-management surfaces. |
| **Admin** | Operations manager. | Full ops nav; financial settings visibly **locked**. |
| **Employee** | Field/fulfilment worker. | **Trimmed** nav (Orders assigned + Account); status actions only; no money/catalog/admin. |

**Tone:** clean, efficient, trustworthy, data-dense but calm. This is a productivity tool — clarity and speed over decoration. Light theme primary; dark theme is a plus (mobile tokens are color-agnostic in typography, so dark is feasible).

## 3. Brand & visual language

The mobile app is a modern, friendly, **blue** fintech-adjacent product. Carry that identity: blue primary, soft neutral surfaces, rounded cards, generous spacing, status-driven color. Below are the **actual tokens** from `lib/design_system/*` — use these verbatim.

### 3.1 Color tokens (from `AppColors`)

| Token | Hex | Use |
|---|---|---|
| Primary | `#2B8CEE` | Primary actions, active nav, links/accents |
| Primary Light | `#BBCCFF` | Light accents, inactive indicators |
| Primary Vivid | `#4877FF` | Emphasis/active dot |
| Link | `#2563EB` | Inline links |
| Gradient blue | `#4C9BFF` → `#0969C9` | Hero/banner accents, KPI header flourish |
| Text Primary | `#13182F` | Headings, primary text |
| Text Secondary | `#6F6F6F` | Secondary/meta text |
| Text Inverse | `#FFFFFF` | On-primary text |
| Background | `#F8FAFC` | App background |
| Surface | `#FEFEFE` | Cards, tables, panels |
| Surface Selected | `#E9EFFF` | Selected row/card, active filter |
| Surface Tint | `#F4F7FF` | Subtle section background |
| Border | `#6F6F6F` | Strong borders |
| Divider | `#C5C5C5` | Dividers |
| Border Subtle | `#F1F5F9` | Card borders, table lines |
| Disabled Track | `#E2E8F0` | Disabled controls |
| **Success** | `#43B75C` (strong `#37954B`, subtle `#ECF8EF`) | Delivered, active, positive |
| **Warning** | `#FFAA00` | In-progress/attention |
| **Error** | `#EE453F` (subtle `#FDECEC`) | Cancelled, destructive, errors |

### 3.2 Status color mapping (order_status → color)

Design a single `StatusBadge` covering all 8 statuses:

| Status | Suggested color | Rationale |
|---|---|---|
| `pending` | Neutral/gray (`#6F6F6F` on `#F1F5F9`) | Awaiting action |
| `confirmed` | Primary (`#2B8CEE` on `#E9EFFF`) | Accepted |
| `pickup_scheduled` | Primary light | Scheduled |
| `picked_up` | Info/teal or primary | In motion |
| `in_progress` | Warning (`#FFAA00` on tint) | Working |
| `out_for_delivery` | Vivid blue (`#4877FF`) | Almost done |
| `delivered` | Success (`#43B75C` on `#ECF8EF`) | Complete |
| `cancelled` | Error (`#EE453F` on `#FDECEC`) | Terminal negative |

Also: `RoleBadge` (Employee neutral / Admin primary / Super Admin vivid), `ActiveBadge` (Active success / Suspended error).

### 3.3 Typography (from `AppTypography`, Figma-exact)

Font: **Nunito** (LTR/English). Arabic parity uses **Cairo** (same numeric scale). Letter-spacing 0; line-height 1.45 for body, 1.10 for H5. For the web dashboard, Nunito (Google Fonts) is the primary face; Inter is an acceptable system fallback if Nunito is unavailable.

| Role | Size / Weight / LH | Dashboard use |
|---|---|---|
| Heading H5 | 24 / 700 / 1.10 | Page titles |
| Body B1 Bold | 20 / 700 / 1.45 | Section titles, KPI values |
| Body B2 (Reg/Bold) | 18 / 400·700 / 1.45 | Card titles, emphasis |
| Body B3 (Reg/Med/SemiBold/Bold) | 16 / 400–700 / 1.45 | Default body, table cells, labels |
| Body B4 (Reg/Med/Bold) | 14 / 400–700 / 1.45 | Table meta, secondary, dense UI |
| Body B5 (Reg/Med/Bold) | 12 / 400–700 / 1.45 | Captions, badges, timestamps |

### 3.4 Spacing (4pt scale, from `AppSpacing`)

`4 · 8 · 12 · 16 · 20` (px). Card padding 16; section gap 20; page gutter 16. Dashboard may extend the scale upward (`24/32/40`) for wide desktop layouts — keep multiples of 4.

### 3.5 Radius (from `AppRadius`)

`8` (buttons/inputs) · `12` (chips, small controls) · `16` (default card) · `20` (large card) · `24` (feature card) · `full/999` (pills, avatars, toggles). Tables/cards default to 16; badges/pills use full.

### 3.6 Shadows

Soft, low-elevation (the app uses subtle card shadows via `AppShadows`). Prefer 1–2 gentle layers on cards/menus; avoid heavy drop shadows — rely on `#F1F5F9` borders + `#FEFEFE` surfaces on `#F8FAFC` background.

---

## 4. Layout system

- **Shell:** fixed left **SidebarNav** (role-filtered) + top bar (global search, notifications, account) + scrollable content with `PageHeader`.
- **Grid:** 12-col responsive; content max-width ~1440; comfortable density with a compact toggle for tables.
- **Breakpoints:** desktop-first (≥1280 primary), graceful down to tablet (≥768). Sidebar collapses to icons < 1024. Not optimized for phones (internal tool), but usable.
- **Navigation (by role):**
  - SA/A: Dashboard · Orders · Customers · Employees · Catalog (Services/Bags/Special items) · Promos · Banners · Notifications · Settings · Activity · Account.
  - E: Orders (assigned) · Account.

---

## 5. Screens to design (priority order)

Full specs in `ADMIN_SCREENS.md`. Design MVP in this order:

1. **Login** + auth/role gate.
2. **Orders list** (the workhorse — tables, filters, status tabs, bulk).
3. **Order detail** (timeline, items, price breakdown, actions).
4. **Update-status** & **assign-employee** dialogs.
5. **Dashboard/Overview** (KPIs + charts + live feed).
6. **Customers** list + detail.
7. **Employees** list + detail + **Roles & access** drawer.
8. **Catalog** (services/categories, bags, special items).
9. **Promo codes** list + editor.
10. **Banners** list + editor (with preview).
11. **Notifications** composer/broadcast.
12. **Settings** (with locked sensitive fields).
13. **Activity logs**.
14. **Account**, **403/404/empty** system screens.

---

## 6. Signature interaction patterns

| Pattern | Design requirement |
|---|---|
| **Order status timeline** | Vertical stepper; completed (success check), current (primary, pulsing/filled), upcoming (muted). Notes + author + timestamp per step. Live-updates. |
| **Status update** | Dialog with current→target, note, and **guard warnings**: irreversible for `delivered`/`cancelled`; disabled illegal/no-op targets. |
| **Assignment** | Searchable employee select; show current assignee; success reflects in list + detail. |
| **Bulk actions** | Selection toolbar; **per-row result** reporting (some may fail — not transactional). Confirm for destructive/broadcast. |
| **Money display** | Always currency-formatted (EGP), right-aligned in tables, read-only styling (no input affordance). |
| **Locked controls** | Sensitive settings show a lock icon + tooltip "Super Admin only" for Admins; disabled but visible. |
| **Empty vs filtered-empty** | Two distinct empty states; filtered variant offers "Clear filters". |
| **Realtime** | Subtle "updated" highlight when a row/timeline changes live; no jarring reflow. |
| **Image handling** | Avatars (signed URL, initials fallback), banner/service images (public URL, upload with preview + progress). |

---

## 7. Component checklist for design

Design these as a reusable kit (details in `ADMIN_COMPONENT_INVENTORY.md`): `AppShell`, `SidebarNav`, `Topbar`, `PageHeader`, `DataTable` (+ toolbar, pagination, bulk bar, skeleton, empty), `KpiCard`, `ChartCard`, `StatusBadge`/`RoleBadge`/`ActiveBadge`/`PromoTypeBadge`, `MoneyText`, `Avatar`, `BannerThumb`, `OrderStatusStepper`, `PriceBreakdownCard`, `OrderItemsTable`, editor `Drawer`s (service/bag/item/promo/banner/role/customer), `NotificationComposer`, `SettingsGroupForm` (+ locked field), `ConfirmDialog`, `Toast`, `EmptyState`, `ErrorState`, `LoadingSkeleton`, form fields (`TextField`, `MoneyField`, `SelectField`, `SearchableSelect`, `DateRangePicker`, `ToggleSwitch`, `ImageUploadField`, `SlugField`).

## 8. State design — mandatory for every data surface

| State | Design |
|---|---|
| **Loading** | Skeletons (not spinners) for first load; button/inline spinners for mutations; keep prior data on refetch. |
| **Empty** | Icon + one-line message + role-appropriate CTA; distinguish no-data vs no-results. |
| **Error** | Icon + **safe message** (use RPC `error.message`) + Retry. Map codes: 401 re-login, 403 forbidden, 404 not found, 409 conflict, 400 validation. Never show raw SQL. |
| **Success** | Toast + optimistic reconcile; realtime confirms. |
| **Forbidden/locked** | Hidden or disabled-with-tooltip per role; also handle server 403 defensively. |

## 9. Accessibility

Internal tool → target **WCAG 2.1 AA**: color contrast (verify status colors on subtle backgrounds), full keyboard operability (tables, dialogs, drawers), visible focus, semantic table markup, form labels/error association, non-color status cues (icon + text, not color alone). Support RTL (Arabic/Cairo) for brand parity.

## 10. Content & formatting rules

- **Currency:** from `app_settings.currency` (EGP) — never hardcode `$`.
- **Dates:** absolute + relative; respect locale.
- **Order numbers:** `CLZ-####` monospace-ish emphasis.
- **Status/labels:** Title Case, human-readable (e.g. `out_for_delivery` → "Out for Delivery").
- **Microcopy:** reuse the backend's user-safe notification strings where relevant.

## 11. Explicitly out of scope for design (no backend)

Do **not** design (see `ADMIN_REQUIREMENTS §18`): payment processing / refunds / transactions; a distinct driver/courier map or live-location tracking; scheduling-capacity calendars; membership-tier management; editing an order's money/items after placement; push-notification campaign analytics. If a stakeholder wants these, they require backend work first — design them only as clearly-labelled future concepts, not functional screens.

## 12. Deliverables requested from Claude Design

1. A **design-token file** (colors, type, spacing, radius, shadow) matching §3.
2. **Core component library** (§7) with all four states (§8).
3. **High-fidelity screens** in the priority order (§5), desktop-first, light theme (dark optional).
4. **Role variants**: Admin (financial settings locked) and Employee (trimmed nav, status-only order detail).
5. **Interaction specs** for the signature patterns (§6): status timeline, status/assign dialogs, bulk actions, locked settings.

---

*End of DESIGN_HANDOFF.md*
