# Technical Debt — Current Inventory

Honest, current list of what's left, ordered by priority. Everything **not**
listed here has been verified done — see `CHANGELOG.md` and the five sprint
reports (`docs/Sprint1_Report.md` – `docs/Sprint4_Report.md`,
`docs/Release_Report.md`) for what was completed and how it was verified.
This file is rewritten each release rather than accumulated — if an item is
gone, it's because it was fixed and confirmed, not because it was quietly
dropped.

---

## 1. Localization breadth
Infrastructure is complete, tested, and RTL/Arabic genuinely works end to
end (Sprint 1, hardened in Sprint 3). Fully migrated to `AppLocalizations`:
Onboarding, Auth (Login + Sign Up), and the shared `ErrorState` /
order-confirmation-dialog widgets (inherited by every screen that uses
them). **Not yet migrated**: Home, Orders, Profile, Create Order, and
Notifications page-body strings (titles, empty-state messages specific to
those screens, remaining snackbars). French has a Language-screen entry
but no translations — `LocaleCubit` silently ignores the code today.

## 2. Accessibility breadth
Done: `OnboardingNextButton` and `AppButton`'s `tinted` variant both meet
the 48dp touch-target minimum without a visible size change; the two
screen-reader-facing tooltip/semanticLabel strings on Auth were fixed and
localized. **Not yet done**: a systematic `Semantics`/label sweep across
Orders/Profile/Create Order/Home, a real WCAG contrast check on the status
palette, text-scaling verification, and focus-traversal audits on the
multi-field forms (Create Order's address form, Profile's edit form).

## 3. Responsiveness breadth
Done: Splash, Auth's hero, and Onboarding's illustration all clamp-scale
with screen width instead of using fixed pixel dimensions. **Not yet done**:
the same treatment for Home/Orders/Profile/Create Order, and a product
decision on whether the app wants a real breakpoint system for tablet/web/
desktop or stays phone-first with graceful scaling only (`web`/`windows`/
`macos` platform folders already exist and build, but the UI hasn't been
designed for anything wider than a phone).

## 4. Repository/datasource test coverage
`SupabaseCreateOrderRepository` has full test coverage (mapping, the new
cache's hit/miss/failure behavior, promo validation) — see
`test/features/create_order/data/repositories/`. The other six repositories
(`Addresses`, `Profile`, `Home`, `Orders`, `Notifications`, `Auth`) have no
repository-level tests yet; each additionally requires mocking
`SupabaseClient`/`GoTrueClient`/`User` for their `currentUser` pattern,
which is why they weren't added in the same pass. **Zero datasource-level
tests exist anywhere** (the raw PostgREST/Edge Function call sites). Golden
tests for design-system widgets and one integration test spanning
auth → create order → order tracking are also still open.

## 5. Create Order — address selection
The flow still uses the signed-in user's **default** saved address for both
pickup and delivery; there's no distinct pickup/delivery picker. The Review
step does show an empty-state + "Add Address" CTA if none exists (a partial
mitigation), but a user with multiple addresses can't choose different ones
for pickup vs. delivery.

## 6. Cursor-based pagination
`OrdersDatasource.getHistoryOrders` and
`NotificationsDatasource.getNotifications` both use a hard `limit: 50` with
no cursor. Fine today; will silently truncate a power user's history once
either list exceeds 50 rows. Needs a keyset cursor (`created_at` + `id`),
not an offset — Supabase/Postgres offset pagination degrades linearly with
table size.

## 7. Client-side role awareness
The Postgres schema and RLS already model `customer`/`employee`/`admin`/
`super_admin`, mirrored into the JWT's `app_metadata`. The Flutter client
has no concept of role at all — every screen assumes "customer." Fine while
there's no employee/admin-facing UI; will need `AuthUser`/`AuthCubit` to
expose the role, and route/screen gating on it, the moment one is planned.

## 8. Offline support
No cache or write queue exists beyond `SupabaseCreateOrderRepository`'s
session-lived, 5-minute TTL cache for catalog/pricing reads (Sprint 4) —
which still requires connectivity for its first fetch and isn't a
substitute for real offline support. A local store (Drift/Hive) behind the
existing repository *interfaces* would be additive, not a rewrite, if this
becomes a priority.

## 9. Supabase Realtime not wired
The backend design supports Realtime on `orders`/`order_status_events`/
`notifications`, but the client still does one-shot reads (`HomeCubit`,
`OrdersCubit` load once and don't re-subscribe). This is the highest-value
feature still on the table for the "live tracking" value proposition the
product promises.

## 10. `copyWith` type-safety trade-off
`core/utils/copy_with.dart`'s sentinel approach (`Object?` params) is
deliberately codegen-free, at the cost of losing compile-time type checking
at each `copyWith` call site. Migrating to **Freezed** would restore that
type safety and add typed unions, at the cost of introducing a
`build_runner` step — an intentional, documented trade-off, not an oversight.

## 11. Deferred strict lints
`unawaited_futures`, `require_trailing_commas`, and
`always_use_package_imports` remain off. The codebase uses relative imports
by convention (and `prefer_relative_imports` is enabled to enforce it) and
has intentional fire-and-forget navigation/animation calls — enabling these
three would be a separate, large, mechanical migration (relative → package
imports touches every one of the ~190 `lib/` files), not a quick lint
toggle.

## 12. Pre-existing product gaps
Carried over from the project's own early planning docs, unchanged by any
sprint: no payments/refunds, no push notification dispatch (`device_tokens`
exists but nothing sends to it), membership tier has no earning rules,
help/chat/FAQ are static no-ops, and change-password is a no-op. These are
deliberate MVP scope cuts, not defects.
