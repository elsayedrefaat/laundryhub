# Technical Debt Ledger

Per the Zero Technical Debt Policy: no TODOs, FIXMEs, temporary implementations,
placeholder code, mock logic in production code, or commented-out code are
permitted without an entry here **and** prior approval.

Each entry must include: what the shortcut is, why it was unavoidable, its
impact, and the plan/condition for resolving it.

## Open items

### Notifications — no real-time delivery; Quick Reorder icon set is smaller than the catalog's

- **What:** [`lib/features/notifications/data/repositories/supabase_notifications_repository.dart`](../../lib/features/notifications/data/repositories/supabase_notifications_repository.dart)
  reads `notifications` with a one-shot `select`, not a Postgres-changes
  stream — a new notification (e.g. from `send_notification`) only appears
  after the next manual `load()`/pull-to-refresh. Separately, Home's
  `ServiceIconType` (`washAndIron`/`ironOnly`/`laundryMachine`) has fewer
  values than Create Order's (`washAndIron`/`ironOnly`/`dryClean`/
  `specialCare`) — see [`lib/features/home/data/repositories/supabase_home_repository.dart`](../../lib/features/home/data/repositories/supabase_home_repository.dart)
  — so a Quick Reorder card for a past dry-clean or special-care order
  shows the generic laundry-machine icon instead of a dedicated one.
- **Why unavoidable:** Phase 9's scope made real-time delivery conditional
  on it being "already supported by the architecture." It isn't: the
  `notifications` table was never added to the `supabase_realtime`
  publication, and no cubit/repository anywhere in this app streams from a
  channel, so there's no existing pattern to extend — building one from
  scratch is a new architectural capability, out of scope for a mock→real
  data migration. The icon gap mirrors Home's pre-existing, deliberate
  choice (documented in `QuickReorderItem`/`ServiceIconType`) to keep its
  own small enum rather than import Create Order's.
- **Impact:** Notifications requires a manual refresh to see new items;
  a small number of Quick Reorder cards show a less specific icon.
- **Resolution plan:** add `alter publication supabase_realtime add table
  notifications;` and a `.stream()`/channel subscription in
  `SupabaseNotificationsRepository` once the app has a first precedent for
  streaming cubits to follow; add `dryClean`/`specialCare` values to Home's
  `ServiceIconType` (and the Quick Reorder card's icon switch) if that gap
  turns out to matter in practice.
- **Status:** open, approved.

### Promo banner — real title/subtitle, but tap action is still a no-op

- **What:** [`lib/features/home/presentation/pages/home_page.dart`](../../lib/features/home/presentation/pages/home_page.dart)'s
  `PromoBanner` now renders the real, highest-priority active `banners`
  row's `title`/`subtitle` (Phase 9), and hides the section entirely when
  none is active. Its `action_type`/`action_target` columns (`order`/
  `promo`/`url`/`none`) are read by nothing — `onClaimTap` is still a no-op,
  as it was before this table was wired up.
- **Why unavoidable:** no design specifies what tapping "Claim Now" should
  do per action type, and a `url` action would need a new `url_launcher`
  dependency this app doesn't otherwise use.
- **Impact:** the banner's content is real, but tapping it does nothing.
- **Resolution plan:** once a destination is designed per `action_type`
  (e.g. `order` → that order's tracking screen, `promo` → Create Order with
  the code pre-filled, `url` → an in-app or external browser view), wire
  `onClaimTap` to resolve `action_target` accordingly.
- **Status:** open, approved.

### Review step has no address-picker UI — pickup/delivery always use the default address

- **What:** [`lib/features/create_order/presentation/pages/review_page.dart`](../../lib/features/create_order/presentation/pages/review_page.dart)
  — the Delivery Address section is still hardcoded display text with a
  no-op "Change" action. `CreateOrderCubit.submitOrder` (now fully wired
  and end-to-end functional — see below) sources ITS address from
  `GetDefaultAddress` and uses the same address id for both pickup and
  delivery; a user with multiple saved addresses can't choose a different
  one per order, or different pickup vs. delivery addresses.
- **Why unavoidable:** building a real address-picker (bottom sheet or
  inline selector) is a UI addition, and Phase 8's rules were UI-minimal
  ("do not modify UI unless absolutely required"). Using the default
  address is the best available behavior without one.
- **Impact:** works correctly for the common case (one address, or a
  clearly-marked default); a multi-address user can't override it per
  order without going to Saved Addresses and changing the default first.
- **Resolution plan:** add an address-picker to the Review step (or a
  dedicated pickup/delivery step) and pass the chosen id(s) into
  `CreateOrderCubit.submitOrder` instead of always using the default.
- **Status:** open, approved.

### Saved Addresses screen has no delete or standalone set-default UI

- **What:** [`lib/features/addresses/presentation/widgets/address_card.dart`](../../lib/features/addresses/presentation/widgets/address_card.dart)
  only exposes an edit action. `AddressesRepository.deleteAddress` and
  `.setDefaultAddress` (Phase 8) are real, tested, Supabase-backed
  capabilities — "default" can only be changed today via the Add/Edit
  form's toggle, which calls `saveAddress` (unchanged from before Phase 8).
- **Why unavoidable:** adding delete/set-default affordances to the list
  row is a UI addition, out of scope under Phase 8's UI-minimal rule.
- **Impact:** a saved address can never be removed from the app, and
  changing the default requires opening its edit form.
- **Resolution plan:** add a delete action (e.g. swipe-to-delete or an
  overflow menu) and a "Set as default" action to `AddressCard`, wired to
  the existing `DeleteAddress`/`SetDefaultAddress` use cases.
- **Status:** open, approved.

### `ProfileCubit.toggleNotifications` — optimistic-only, no persistence

- **What:** [`lib/features/profile/presentation/cubit/profile_cubit.dart`](../../lib/features/profile/presentation/cubit/profile_cubit.dart)
  — the Profile screen's notifications toggle flips `ProfileData` in memory
  only; it doesn't call `ProfileRepository`/`ProfileDatasource.updateNotifications`
  (which already exists), so the preference doesn't survive past the current
  `ProfileCubit` instance.
- **Why unavoidable:** out of scope for the auth migration (Phase 6), which
  covers signed-in identity and the profile *read* path, not every profile
  field's write path.
- **Impact:** the toggle visually works but silently reverts on next load.
- **Resolution plan:** add an `UpdateNotifications` use case calling the
  existing datasource method, mirroring `UpdateLanguage`.
- **Status:** open, approved.

### Profile screen — rows with no destination screen

- **What:** [`lib/features/profile/presentation/pages/profile_page.dart`](../../lib/features/profile/presentation/pages/profile_page.dart)
  — "Payment methods" is rendered per Figma but has no `onTap` (no-op),
  since a payment-methods screen is not in scope. ("Edit profile", "Saved
  addresses", "Language", "Security", "Help & support", and "Log out" were
  originally on this list too — all six are now wired to real
  screens/actions; see the entry below for the internal gaps those screens
  still have.)
- **Why unavoidable:** building a payment-methods screen was not part of the
  requested screen set.
- **Impact:** this row is visually complete and reachable but inert.
- **Resolution plan:** wire the row's `onTap` to its real destination once
  that screen/feature is built; no change needed to `ProfileMenuRow` itself,
  which already accepts an `onTap` callback per row.
- **Status:** open, approved.

### Language / Security / Help & Support screens — content and actions with no backing feature

- **What:**
  [`lib/features/profile/presentation/pages/language_page.dart`](../../lib/features/profile/presentation/pages/language_page.dart),
  [`security_page.dart`](../../lib/features/profile/presentation/pages/security_page.dart), and
  [`help_support_page.dart`](../../lib/features/profile/presentation/pages/help_support_page.dart)
  are all real, navigable screens (not no-ops), but each has an inner gap:
  selecting "Arabic" or "French" on the Language screen only persists the
  *label* through `ProfileCubit.updateLanguage` — the app has no Arabic/French
  translation catalog (only the Cairo/Nunito font-family split by locale
  already documented elsewhere), so the UI itself doesn't actually change
  language. Security's "Change password" row has no destination (no
  password-change screen exists). Help & Support's "Chat with support" card
  and all three FAQ rows are no-ops (no live-chat backend, and no FAQ
  answer content was designed for any of the three questions).
- **Why unavoidable:** a real i18n catalog, a change-password flow, a chat
  backend, and FAQ answer content are all out of scope for these
  mockup-driven screens.
- **Impact:** the Language screen's selection is cosmetic beyond English;
  Security's password row and every Help & Support action are inert.
- **Resolution plan:** wire a real `flutter_localizations`/ARB-based catalog
  for Arabic and French; build a change-password screen; integrate a chat
  SDK; write FAQ answer content and either a detail screen or inline
  expansion per question.
- **Status:** open, approved.

## Resolved items

### Auth — Login/Sign-Up were UI-only stubs; Profile read from an in-memory repository

- **What:** `LoginPage`/`SignupPage` validated their forms and always
  navigated to Home regardless of the entered credentials; "Log out" was a
  no-op with no auth flow to log out *to*; `ProfileRepository` was bound to
  `InMemoryProfileRepository` (fixed sample data).
- **Resolution:** Phase 6 wired Login, Sign Up, Log out, and Forgot Password
  to real Supabase Auth (via a new `features/auth` domain/data/presentation
  layer — see `AuthRepository`, `AuthCubit`) and switched `ProfileRepository`
  to the already-built `SupabaseProfileRepository`, which reads/writes the
  signed-in user's `profiles` row.
- **Resolved:** 2026-07-25.

### `InMemoryCreateOrderRepository` / `InMemoryOrdersRepository` — mock catalog, promo, and order data

- **What:** the Create Order flow's catalog (`service_categories`/`services`/
  `bag_options`/`special_items`) and pricing estimate, promo validation, and
  the Orders screen's active/history orders + rating all read from
  fixed in-memory sample data (`SAVE20` was the only promo code that ever
  worked; order placement was a UI stub with no backend call at all).
- **Resolution:** Phase 7 replaced both repositories with
  `SupabaseCreateOrderRepository`/`SupabaseOrdersRepository` — direct
  table reads for the catalog + `app_settings` pricing config, the real
  `validate_promo`/`create_order`/`submit_order_rating` Edge Functions for
  anything server-priced or written, and embedded-relation queries
  (`order_items`/`order_status_events`/`order_ratings`) to avoid N+1
  reads. Also fixed a `validate_promo` RPC bug found during integration
  (see `20260726000000_fix_validate_promo_envelope.sql`) that silently
  dropped its response payload. `submitOrder` was built and unit-tested but
  not yet wired to the Review screen at the time — see the entry below for
  when that was finished.
- **Resolved:** 2026-07-26.

### `InMemoryAddressesRepository` — mock addresses; `submitOrder` unwired for lack of a real address

- **What:** Saved Addresses read from fixed in-memory sample data with
  fake string ids (`'work'`/`'home'`); the Review step's "Confirm" button
  only ever showed a success dialog, since `submitOrder` (Phase 7) had no
  real address id to submit.
- **Resolution:** Phase 8 replaced `AddressesRepository` with
  `SupabaseAddressesRepository` — real CRUD + default-address management
  against `addresses` (soft-deleted via `deleted_at`, one default per user
  enforced by the schema's own partial unique index). `CreateOrderCubit.
  submitOrder` now sources a real address id via the new `GetDefaultAddress`
  use case and calls through to a real `create_order` Edge Function
  request end-to-end; the Review step's "Confirm" button is wired to it,
  showing the real success dialog or a real error.
- **Resolved:** 2026-07-26.

### `InMemoryHomeRepository` / `InMemoryNotificationsRepository` — mock Home and Notifications data

- **What:** Home's user name/pickup location/active order/reorder history
  and the Notifications list all read from fixed in-memory sample data.
- **Resolution:** Phase 9 replaced both with `SupabaseHomeRepository`/
  `SupabaseNotificationsRepository`. Home's user name and pickup location
  are sourced from the already-built `ProfileRepository`/
  `AddressesRepository` (the same cross-feature reuse precedent as
  `CreateOrderCubit`'s `GetDefaultAddress`); its active order and Quick
  Reorder candidates come from a new `HomeDatasource` reading `orders`/
  `order_items` directly with their own column projection (kept separate
  from `OrdersDatasource` since Home's `ActiveOrder`/`QuickReorderItem` are
  intentionally simpler than `TrackedOrder` and need different columns,
  e.g. `pickup_date`/`pickup_period`/`catalog_slug`). The Home screen's
  existing `PromoBanner` section is now data-driven from the `banners`
  table's highest-priority currently-active row (RLS already filters to
  active + in-schedule-window rows), hidden entirely when none exists.
  Notifications reads the `notifications` table directly, mapping its
  `type_key` column (already documented as "visual treatment
  (delivery/delivered/offer)") straight onto `NotificationIconType`. See
  the two entries above for this phase's remaining gaps (no real-time
  delivery; banner tap has no destination yet).
- **Resolved:** 2026-07-26.
