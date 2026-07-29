# 03 — User Flows

Every customer flow in the Cleanzy app, documented with the happy path, alternate paths, and error/recovery paths. Each flow ends with the **backend touchpoints** it will need. Behaviors not defined in the current code are marked **(Assumption)**.

> **Supabase revision.** Auth flows are powered by **Supabase Auth** (email/password + Google/Apple OAuth, plus OTP/reset/MFA) via the Supabase client SDK — not custom `/auth/*` endpoints. Data flows use Supabase (Postgres + RLS), with sensitive operations (order create/quote, promo validation) as Edge Functions/RPCs. Endpoint names below are indicative of the *operation*, not literal REST routes.

Conventions: states referenced are the actual sealed/enum states in code (`Loading`, `Loaded`, `Error`, etc.). "Stub" means the action currently has no backend and simply navigates.

---

## 1. Authentication flow

### Entry
Splash (2s) → Onboarding (3 slides; Skip or finish) → Login.

### Happy path — Login
1. User enters email/phone + password.
2. Client validation: identifier required; password required, ≥ 6 chars.
3. On valid input → **currently** routes straight to Home (stub). **Target:** call auth API, receive token + user, store session, route to Home.

### Happy path — Sign up
1. User enters full name, email/phone, password, confirm password.
2. Validation: all required; password ≥ 6; confirm must match.
3. On valid → **currently** routes to Home (stub). **Target:** create account, (trigger phone verification — *Assumption*), establish session, route to Home.

### Alternate paths
- **Social sign-in (Google/Apple):** bypasses form, routes to Home (stub). Target: OAuth → session.
- **Switch Login ⇄ Sign up:** footer links.
- **Remember me:** toggle (default on); no effect today. Target: controls session persistence length.

### Error / recovery
- **Invalid fields:** inline validation messages; submit blocked.
- **Forgot password:** shows snackbar "Password reset is not available yet." Target: reset-request flow.
- **Wrong credentials / network (target):** show `Failure.message`; user retries.

### Backend touchpoints
**Supabase Auth**: `signUp`, `signInWithPassword`, `signInWithOAuth` (Google/Apple), `signOut`, token refresh (SDK-managed), password reset, phone OTP verification. A `handle_new_user` trigger provisions the `profiles` row (`role = customer`). Supabase sessions/tokens gate all authenticated flows below via RLS.

---

## 2. Launch & session resolution flow (target)

### Current
Splash always → Onboarding → Login, regardless of prior state.

### Target (Assumption)
Splash resolves session: valid session → Home; no session → Onboarding (first launch) or Login (returning). Requires an "onboarding seen" flag and stored session token.

---

## 3. Home dashboard flow

### Happy path
1. Enter Home tab → `HomeCubit.load()` → `Loading`.
2. Fetch `HomeData` (greeting, pickup location, active order?, quick-reorder list) → `Loaded`.
3. Render greeting, location card, active-order card (if any), Quick Reorder cards, promo banner.

### Alternate paths
- **Change pickup location:** open bottom sheet → pick saved address → card updates in place (local only; **not persisted** today).
- **Tap Schedule Pickup:** → Create Order (step 1).
- **Tap a Quick Reorder card:** → Create Order at step 2, pre-filled via `CreateOrderPrefill` (service id, bag id, special-item quantities).
- **No active order:** card region shows empty state.
- **No reorder history:** Quick Reorder list empty state.

### Error / recovery
- Load failure → `HomeError(message)` with retry.

### Backend touchpoints
`GET /home` (aggregate) or composed calls for profile name, active order, and reorder history. Location list from addresses service.

---

## 4. Browse services & Create Order flow

Single flow, one `CreateOrderCubit` + `CreateOrderDraft` shared across 4 steps (draft survives step nav, discarded on exit).

### Step 1 — Select Service
1. `loadServiceOptions()` → `CatalogStatus.loading` → `loaded` with 4 services.
2. User selects one → stored in draft → Next.
- Error: `CatalogStatus.error` + message + retry.

### Step 2 — Bag & Items
1. `loadBagAndItems()` loads bag options + special items (each with own `CatalogStatus`).
2. User picks one bag; adjusts special-item quantities (stepper, clamped 0–99).
3. Next.
- **Prefill path:** entering here from Quick Reorder runs `applyPrefill` — loads catalog, selects the past service & bag by id, and applies saved quantities.
- Error: per-section error state + retry.

### Step 3 — Schedule
1. Defaults seeded: pickup = today morning, delivery = tomorrow morning.
2. User selects pickup date + period (morning/afternoon) and delivery date + period.
3. **Business rule:** selecting a pickup pushes delivery to ≥ pickup + 1 day; delivery selection is clamped to never fall on/before pickup.
4. Next enabled only when pickup and delivery are both set (they are, by default).

### Step 4 — Review & confirm
1. Shows delivery address *(hardcoded today — not wired to Addresses)*, service details, schedule summary, promo field, price breakdown.
2. **Apply promo:** `applyPromoCode` → `PromoStatus.checking` → `applied` (discount) or `invalid` (message). Only `SAVE20` works today.
3. Price breakdown: subtotal, shipping (10), tax (8%), −promo, total — all client-computed.
4. **Confirm:** **currently** shows `OrderConfirmationDialog` only — no order created. Dialog offers "Track Your Order" (→ Orders) or "Back To Home" (→ Home).

### Alternate / error paths
- Back navigation between steps preserves the draft.
- Leaving the flow discards the draft (no saved cart).
- Catalog/promo errors surface friendly messages with retry.

### Backend touchpoints
`GET /catalog/services`, `GET /catalog/bags`, `GET /catalog/special-items`, `POST /orders/quote` (server-authoritative pricing — *recommended*), `POST /promo/validate`, `GET /schedule/slots` (real availability — *Assumption*), **`POST /orders` (create order)**.

---

## 5. Cart / draft flow

**There is no persistent cart.** The "cart" is the transient `CreateOrderDraft` inside the Create Order cubit. It holds the selected service, bag, special items + quantities, pickup/delivery slots, promo code, and computed totals. It exists only for the flow's lifetime.

### Implication
If the product later wants a saved/abandoned cart (resume later, cross-device), that is a **new** backend capability (persist draft per user). Not present today; flagged in `04_DATABASE_PLAN.md` as an optional entity.

---

## 6. Checkout / order confirmation flow

### Happy path (target)
1. Review → Confirm → `POST /orders` with the draft.
2. Backend validates catalog ids, recomputes total, applies promo, persists order in initial status (e.g. **Confirmed/Pending**), returns the created order.
3. App shows success dialog → Track (Orders) or Home.

### Current
Confirm shows the dialog with no persistence; the order the user later "tracks" is unrelated sample data.

### Error / recovery (target)
- Payment/validation/network failure → error message, stay on Review, allow retry. (Payment integration itself is out of MVP scope.)

### Backend touchpoints
`POST /orders`, then order appears in `GET /orders`.

---

## 7. Orders & tracking flow

### Happy path
1. Orders tab → `OrdersCubit.load()` → `Loading` → `Loaded(OrdersData)`.
2. **Active tab:** one in-transit order + 4-step vertical timeline (`completed`/`current`/`upcoming`) + ETA label.
3. **History tab:** delivered/cancelled orders (date, service summary, tap for detail).
4. Tap order → Order Detail (passed as `extra`).

### Order detail
- **Active:** timeline + ETA + "Receipt" affordance (no price breakdown yet for active orders).
- **Completed:** receipt (line items, shipping, tax, total) + rating widget.

### Alternate paths
- **Rate a delivered order:** select 1–5 → `submitRating` → persists (in-memory today). Returns updated order or `null` on failure (screen can revert optimistic stars).
- **No active order:** Active tab empty state.
- Reached also from a notification (target deep link) or Profile → Order history.

### Error / recovery
- Load failure → `OrdersError(message)` + retry.
- Rating failure → returns `null`; UI reverts.

### Backend touchpoints
`GET /orders`, `GET /orders/{id}`, `POST /orders/{id}/rating`. **Timeline events are produced by the Employee Portal** advancing order status.

> **Migration note.** Detail screens currently receive a fully-hydrated `TrackedOrder` via navigation `extra`. With a backend, deep links / refresh will need `GET /orders/{id}` by id.

---

## 8. Addresses flow

### Happy path
1. Profile → Saved addresses → `AddressesCubit.load()` → list.
2. Add → form (label, street, city, default toggle) → save → list reloads.
3. Edit → same form pre-filled (passed as `extra`) → save.
4. Setting an address default clears any other default.

### Alternate / gaps
- **Delete:** not implemented in UI or repository today (gap).
- **Use in Create Order:** Review address is hardcoded; wiring this flow into checkout is pending.

### Error / recovery
- Save/load failure → `AddressesError(message)`. Save returns a success boolean so the form knows whether to pop.

### Backend touchpoints
`GET /addresses`, `POST /addresses`, `PUT /addresses/{id}`, `DELETE /addresses/{id}`, default handling server-side.

---

## 9. Notifications flow

### Happy path
1. Open Notifications (from Home/Profile) → `NotificationsCubit.load()` → list of cards (icon type, title, description, relative time, unread flag).

### Alternate / gaps
- **Mark as read:** not implemented (gap).
- **Push delivery:** not implemented — no tokens, no FCM/APNs.
- **Tap → deep link to order:** not implemented (target).

### Error / recovery
- Load failure → `NotificationsError(message)` + retry.

### Backend touchpoints
`GET /notifications`, `POST /notifications/{id}/read` (or bulk), device-token registration, push provider integration, deep-link payloads.

---

## 10. Profile flow

### Happy path
1. Profile tab → `ProfileCubit.load()` → `Loaded(ProfileData)`.
2. Render hero (name, avatar placeholder, verified phone, email), stats (orders, tier, next pickup), grouped setting rows.

### Alternate paths
- **Edit profile:** name + email editable (phone read-only/verified) → save → persists → pop.
- **Saved addresses / Order history / Help & support:** navigate.
- **Payment methods:** no-op (no screen).
- **Log out:** no-op (no session).

### Error / recovery
- Load/update failure → `ProfileError(message)`. Updates return a success boolean.

### Backend touchpoints
`GET /profile`, `PUT /profile`, plus addresses/orders services for counts.

---

## 11. Settings flows

### Notifications toggle
Optimistic flip in Profile state; **not persisted** today. Target: `PUT /profile/preferences`.

### Language
Selecting Arabic/French persists only the **label** (`updateLanguage`); no real translation catalog, so UI language doesn't actually change. Target: real i18n (out of MVP) + persisted preference.

### Security
Face ID + 2FA toggles persist (in-memory) via `updateSecuritySettings`. "Change password" is a no-op. Target: `PUT /profile/security` for 2FA; biometric is device-local; `POST /auth/change-password`.

### Help & support
Screen exists; "Chat with support" and all FAQ rows are no-ops (no chat backend, no FAQ content). Target: chat integration + FAQ content service.

### Backend touchpoints
`PUT /profile/preferences`, `PUT /profile/security`, `POST /auth/change-password`, i18n catalog, support/FAQ services.

---

## 12. Cross-flow summary — backend touchpoints

| Flow | Primary endpoints (target) |
|---|---|
| Auth | register, login, social, logout, refresh, password reset, phone verify |
| Session resolution | validate token, onboarding-seen flag |
| Home | aggregate: profile name, active order, reorder history |
| Create Order | catalog (services/bags/items), quote, promo validate, slots, create order |
| Checkout | create order |
| Orders & tracking | list orders, order detail, submit rating |
| Addresses | list / create / update / delete / set-default |
| Notifications | list, mark read, device token, push |
| Profile & settings | get/update profile, preferences, security, change password |

Detailed entity requirements behind these touchpoints are in `04_DATABASE_PLAN.md`.
