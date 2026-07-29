# Roadmap

This is the honest, current "what's next" list — sourced from
[`docs/TECH_DEBT.md`](docs/TECH_DEBT.md), which is rewritten each release
rather than accumulated, so nothing here is a stale leftover from an early
planning doc. If something isn't listed, it's been verified done (see
[`CHANGELOG.md`](CHANGELOG.md) and the sprint reports in
[`docs/`](docs)).

## Near-term

1. **Finish localization breadth** — `AppLocalizations` fully covers
   Onboarding, Auth, and shared widgets; Home/Orders/Profile/Create
   Order/Notifications page-body strings still need migrating. French has a
   placeholder entry on the Language screen with no translations yet.
2. **Extend accessibility coverage** — done for Auth/Onboarding/Splash
   (48dp touch targets, semantic labels); still needed for
   Home/Orders/Profile/Create Order, plus a real WCAG contrast check on the
   status-badge palette and a focus-traversal audit on multi-field forms.
3. **Extend responsive-layout coverage** — done for Splash/Auth's
   hero/Onboarding's illustration (clamp-scaling instead of fixed pixels);
   still needed for Home/Orders/Profile/Create Order, plus a product
   decision on whether to design real tablet/web/desktop breakpoints or
   stay phone-first with graceful scaling (the `web`/`windows`/`macos`
   platform targets build today but the UI hasn't been designed past phone
   width).
4. **Distinct pickup/delivery addresses in Create Order** — currently one
   saved default address is used for both legs of the order.
5. **Supabase Realtime for live order tracking** — the schema
   (`orders`/`order_status_events`/`notifications`) already supports it;
   the client still does one-shot reads. This is the highest-value feature
   still on the table for the "live tracking" product promise.
6. **Cursor-based pagination** — order and notification history use a hard
   `limit: 50` with no cursor today; will silently truncate a power user's
   history. Needs a keyset cursor (`created_at` + `id`), not offset
   pagination.

## Medium-term

7. **Client-side role awareness** — Postgres already models
   `customer`/`employee`/`admin`/`super_admin` in RLS and the JWT; the
   Flutter client has no concept of role yet. Needed the moment an
   employee/admin-facing UI is planned.
8. **Repository/datasource test coverage** — extend the pattern established
   in `SupabaseCreateOrderRepository`'s tests to the other six repositories,
   then add datasource-level tests (currently zero exist).
9. **Offline support** — no cache or write queue beyond
   `SupabaseCreateOrderRepository`'s 5-minute TTL catalog cache, which still
   requires connectivity for its first fetch. A local store (Drift/Hive)
   behind the existing repository *interfaces* would be additive, not a
   rewrite.
10. **`copyWith` → Freezed migration** — the current codegen-free sentinel
    approach (`lib/core/utils/copy_with.dart`) trades compile-time type
    safety for no `build_runner` step. Migrating to Freezed would restore
    type safety and add typed unions, at the cost of introducing codegen.

## Explicitly out of scope for now

Payments/refunds, push-notification dispatch, membership-tier earning
rules, and a real help/chat/FAQ flow are deliberate MVP scope cuts, not
defects — revisit only if the product direction calls for them.

## Contributing to the roadmap

If you'd like to pick up one of these, open an issue first describing your
approach — see [`CONTRIBUTING.md`](CONTRIBUTING.md).
