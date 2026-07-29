# ADMIN_COMPONENT_INVENTORY.md — Cleanzy Admin Dashboard

> **Purpose.** The complete reusable UI component inventory for the React Admin Dashboard, derived from the screens in `ADMIN_SCREENS.md` and the data shapes in `DATABASE_MAPPING.md`. Every component is grounded in data/operations that **already exist** in the backend; components serving not-yet-built backend are flagged **(needs backend — §18)**.
>
> **Stack assumption (recommended, not mandated):** React + TypeScript, a headless table lib (TanStack Table), a component primitive layer (shadcn/ui or MUI), Supabase JS client, and a charting lib (Recharts/Chart.js). Tokens come from the app's design system (see `DESIGN_HANDOFF.md`).

---

## 1. Layout & shell

| Component | Responsibility | Key props / notes |
|---|---|---|
| `AppShell` | Overall frame: sidebar + topbar + content. | `role` (filters nav) |
| `SidebarNav` | Left navigation, **role-filtered** (E sees Orders + Account only). | `items[]`, `activePath`, `role` |
| `NavItem` | Single nav link w/ icon, active state, optional badge (e.g. unassigned count). | `icon,label,to,badge` |
| `Topbar` | Global search, notifications bell, account menu, environment/date. | |
| `AccountMenu` | Avatar dropdown: profile, settings, logout. | |
| `PageHeader` | Title, breadcrumb, primary/secondary actions slot. | `title,actions` |
| `Breadcrumbs` | Path trail for detail screens. | |
| `ContentContainer` | Max-width, padding, responsive gutters. | |
| `RoleGate` | Renders children only if role allowed; also disables + tooltips. | `allow: Role[]`, `mode:'hide'|'disable'` |
| `SectionCard` | Titled surface card for grouping (used across detail screens). | `title,actions,children` |

---

## 2. Data display — tables

| Component | Responsibility | Notes |
|---|---|---|
| `DataTable` | Generic table: columns, sorting, row selection, sticky header, density. | Built on TanStack Table; server-driven |
| `DataTableToolbar` | Search + filters + column visibility + bulk-action bar host. | |
| `BulkActionBar` | Appears on selection: assign, status, cancel, suspend, export. | `selectedIds`, per-row result reporting |
| `TablePagination` | Page size (25/50/100), next/prev, total count; **keyset-capable**. | §18.12 for cursor mode |
| `ColumnHeaderSort` | Sortable header cell (asc/desc/none). | |
| `TableSkeleton` | Loading rows placeholder. | `rows,cols` |
| `TableEmptyState` | Distinguishes "no data" vs "no results (clear filters)". | `variant` |
| `RowActionsMenu` | Per-row ⋯ menu (view, status, assign, …). | role-aware items |
| `ExpandableRow` | For activity-log metadata JSON, order items. | |

---

## 3. Data display — cards, badges, primitives

| Component | Responsibility | Notes |
|---|---|---|
| `KpiCard` | Metric tile: label, value, delta, sparkline, click-through. | Dashboard |
| `StatCard` | Compact stat (orders count, avg rating). | |
| `StatusBadge` | Order status pill with color mapping for all 8 `order_status` values. | `status` → color (see DESIGN_HANDOFF) |
| `RoleBadge` | Employee / Admin / Super Admin pill. | |
| `ActiveBadge` | Active / Suspended / Inactive indicator. | |
| `PromoTypeBadge` | Flat / Percent tag. | |
| `MoneyText` | Formats `numeric` with `app_settings.currency` (EGP). | `amount,currency` |
| `DateTimeText` | Localized date/time + relative ("2h ago"). | |
| `PeriodChip` | Morning / Afternoon slot chip. | |
| `Avatar` | Resolves `avatar_path` → signed URL; initials fallback. | `path,name` |
| `BannerThumb` | Resolves `banners.image_path` → public URL thumbnail. | |
| `EmptyState` | Generic icon + message + optional CTA. | reused across lists/tabs |
| `ErrorState` | Icon + safe message + Retry (maps RPC error codes). | `error,onRetry` |
| `LoadingSkeleton` | Card/line/detail skeleton variants. | |
| `InlineSpinner` | Button/inline loading. | |
| `Toast` / `useToast` | Success/error notifications. | |
| `ConfirmDialog` | Reusable confirm (destructive variant for cancel/delete/broadcast). | `title,body,confirmLabel,variant` |
| `CountUpTile` | Optional animated KPI value. | |

---

## 4. Order-specific components

| Component | Responsibility | Backing |
|---|---|---|
| `OrderStatusStepper` | Vertical timeline from `order_status_events` (completed/current/upcoming). | `order_status_events` |
| `OrderStatusSelect` | Status target picker with guard hints (finalized/no-op). | `update_order_status` |
| `UpdateStatusDialog` | Status + note → RPC; handles conflict/validation errors. | `update_order_status`/`complete_order` |
| `AssignEmployeeDialog` | Searchable employee select → `assign_employee`. | `assign_employee` |
| `OrderItemsTable` | kind, label, unit_price, qty, line_total. | `order_items` |
| `PriceBreakdownCard` | subtotal/shipping/tax/discount/total (**read-only**). | `orders` snapshot |
| `OrderAddressCard` | Pickup + delivery address blocks. | `addresses` |
| `OrderCustomerCard` | Name/email/phone + link. | `profiles` |
| `OrderScheduleCard` | Pickup/delivery date + period. | `orders` |
| `RatingDisplay` | Read-only stars + comment. | `order_ratings` |
| `OrderStatusFilterTabs` | Segmented control across the 8 statuses + All. | |
| `CarrierEtaChip` | carrier_label / eta_label display. | |

---

## 5. Form components

| Component | Responsibility | Notes |
|---|---|---|
| `Form` / `useForm` | Wrapper (react-hook-form + zod) with error surfacing. | |
| `TextField` | Text/email/tel input + validation. | |
| `TextareaField` | Notes, descriptions. | |
| `MoneyField` | numeric(10,2), ≥0, currency-aware. | catalog/promo |
| `NumberField` | Integer inputs (limits, sort_order, quantity). | |
| `SelectField` | Single select (category, employee, role, type). | |
| `SearchableSelect` | Async/searchable (employee, user pickers). | |
| `MultiSelect` | Multi-value (e.g. filter values). | |
| `DateField` / `DateRangePicker` | Dates + valid windows + list filters. | |
| `PeriodSelect` | morning/afternoon. | |
| `ToggleSwitch` | is_active / is_default / is_most_popular / booleans. | |
| `SlugField` | Auto-slugify + uniqueness hint. | catalog/promo unique slug/code |
| `ImageUploadField` | Upload to a bucket, store returned path, preview. | `bucket`, `avatars`/`banners`/`service-icons` |
| `JsonValueEditor` | For generic `app_settings` jsonb values. | settings |
| `FormActions` | Save/Cancel row with dirty/disabled/loading. | |
| `FieldLockedHint` | Shows lock + "Super Admin only" for sensitive settings. | tax_rate/currency |

---

## 6. Filter & search components

| Component | Responsibility |
|---|---|
| `SearchInput` | Debounced global/list search. |
| `FilterBar` | Horizontal quick filters. |
| `FilterDrawer` | Advanced filters panel with Apply/Clear. |
| `FilterChip` | Active-filter chip w/ remove. |
| `ActiveFiltersRow` | Shows applied filters + "Clear all". |
| `StatusFilter` | Enum-based order status filter. |
| `RoleFilter` | Role filter (employees). |
| `ActiveStateFilter` | Active/suspended. |
| `DateRangeFilter` | Reusable range filter. |

---

## 7. Overlay components

| Component | Responsibility |
|---|---|
| `Dialog` / `Modal` | Base modal primitive. |
| `Drawer` | Side panel for editors (catalog, promo, banner, roles). |
| `ConfirmDialog` | (also §3) destructive confirmations. |
| `Popover` | Inline menus/date pickers. |
| `Tooltip` | Hints, locked-field explanations. |
| `SheetPreview` | Live preview (banner card, notification card). |

---

## 8. Domain editor components (composed)

| Component | Screen | Backing |
|---|---|---|
| `ServiceEditorDrawer` | Catalog services | `services` + `service-icons` |
| `CategoryEditorForm` | Catalog categories | `service_categories` |
| `BagOptionEditorDrawer` | Catalog bags | `bag_options` |
| `SpecialItemEditorDrawer` | Catalog special items | `special_items` |
| `PromoEditorDrawer` | Promos | `promo_codes` |
| `BannerEditorDrawer` | Banners | `banners` + `banners` bucket |
| `NotificationComposer` | Notifications | `send_notification` |
| `SettingsGroupForm` | Settings | `update_app_settings` |
| `RoleAccessDrawer` | Employees | `profiles.role` (trigger-guarded) |
| `CustomerEditDrawer` | Customer detail | `profiles` |

---

## 9. Chart & analytics components

| Component | Responsibility | Backing |
|---|---|---|
| `OrdersOverTimeChart` | Line — orders by day/week. | `orders.created_at` |
| `OrdersByStatusChart` | Donut/bar — status distribution. | `orders.status` |
| `RevenueTrendChart` | Line — revenue over period. | `orders.total` (delivered) |
| `RatingDistributionChart` | Bar — 1–5 stars. | `order_ratings.stars` |
| `PromoPerformanceChart` | Bar — uses per code. | `orders.promo_code_id` |
| `EmployeeWorkloadChart` | Bar — delivered per employee. | `orders.assigned_employee_id` |
| `Sparkline` | Inline KPI trend. | |
| `ChartCard` | Card wrapper w/ title, range, loading/empty/error. | |

*(Charts consume aggregations; a KPI/reporting view is recommended — §18.10.)*

---

## 10. Utility / infra components & hooks

| Component / hook | Responsibility |
|---|---|
| `useSupabase` | Shared client. |
| `useRpc` | Calls Edge Function/RPC, parses `{ok/success,data,error}`, maps status codes. |
| `useRealtimeOrders` | Subscribe to `orders` (RLS-filtered). |
| `useRealtimeTimeline(orderId)` | Subscribe to `order_status_events`. |
| `usePagination` / `useCursorPagination` | Offset + keyset. |
| `useRole` | Current role from JWT; drives `RoleGate`. |
| `useStorageUrl(bucket,path)` | Public/signed URL resolver. |
| `useMoneyFormat` | Currency formatting from `app_settings.currency`. |
| `ErrorBoundary` | Catch render errors per section. |
| `ProtectedRoute` | Auth + role guard on routes. |
| `PermissionDeniedView` | 403 surface. |
| `NotFoundView` | 404 surface. |
| `AuditMetaViewer` | Pretty-print `activity_logs.metadata` jsonb. |

---

## 11. Component ↔ state coverage checklist

Every list/detail component must implement the four states (global standard, `ADMIN_REQUIREMENTS §16`):

| Component family | Loading | Empty | Error | Success |
|---|---|---|---|---|
| `DataTable` | `TableSkeleton` | `TableEmptyState` (data vs filter) | `ErrorState`+Retry | row update + `Toast` |
| Detail cards | `LoadingSkeleton` | contextual empty | 404/403 view | inline reconcile + `Toast` |
| Editor drawers | `InlineSpinner` on save | n/a | field + form errors (unique/CHECK) | close + `Toast` |
| Dialogs (status/assign) | button spinner | n/a | RPC code → message | close + realtime reflect |
| Charts | `ChartCard` loading | zero-baseline empty | per-card error+Retry | re-render on range change |

---

## 12. Reuse from the mobile design system (parity, not import)

The Flutter app already defines analogous primitives (see `lib/design_system/widgets/*`): `StatusBadge`, `EmptyState`, `ErrorState`, `LoadingState`, `AppButton`, `AppCard`, `OrderProgressBar`, `StepProgressIndicator`, `QuantityStepper`, `SelectableCard`. The React inventory should **mirror their semantics and tokens** (colors, radius, spacing, typography — `DESIGN_HANDOFF.md`) for brand consistency, re-implemented in React (not shared code).

---

*End of ADMIN_COMPONENT_INVENTORY.md*
