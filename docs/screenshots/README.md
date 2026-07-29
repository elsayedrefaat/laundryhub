# Screenshots — Status

Honest status of the requested screenshot set, and exactly how to finish it.
Nothing in this repository presents a mockup or placeholder as a real
screenshot — this file exists so that gap is documented instead of hidden.

## Current status: not yet captured

This session set up a real, running instance of the app (Flutter Web, via
`flutter run -d web-server`, driven through an automated browser tool) to
capture genuine screenshots, but the browser-automation tool's screen
compositor did not stay available for this session (it produced one
successful frame, then stopped responding to further capture requests) —
an environment/tooling limitation, not a decision to skip this. No
screenshot in this repository is fabricated or AI-generated; the honest
answer today is that none are captured yet.

## What would be captured without a backend

This portfolio repository intentionally ships without live Supabase
credentials (see [`SECURITY.md`](../../SECURITY.md)). `Supabase.initialize()`
only needs syntactically-valid, non-empty strings to boot the app
(confirmed in `lib/main.dart`) — it doesn't validate connectivity until a
real network call is made. That means these screens are reachable and
screenshot-able **without** any backend at all:

- Splash
- Onboarding
- Login / Sign Up
- A naturally-occurring error state (any screen that tries to fetch data
  against the placeholder host will hit the app's own `ErrorState` widget)
- Responsive views at different viewport widths (resize the same reachable
  screen)

## What requires a real backend

Home, Create Order (all 4 steps), Orders, Order Tracking, Notifications,
Profile/Settings, and any genuine empty-state (e.g. "no saved addresses")
all require a Supabase project with the migrations and `seed.sql` applied,
since they render real fetched data. There is no admin/analytics
**Dashboard** screen in this application — the client has no admin-facing
UI yet (see [`ROADMAP.md`](../../ROADMAP.md)) — so no `dashboard.png` will
ever be a real screenshot of this app; a future admin surface would need to
be built first.

## How to capture the full set yourself

```bash
cp .env.EXAMPLE .env
# fill in your own Supabase project's URL + anon key
supabase db reset            # applies migrations/ then seed.sql
flutter run -d chrome        # or: flutter run -d web-server
```

Sign in as a guest (anonymous sign-in — enable it in your Supabase
project's Auth settings) to reach every screen without creating a real
account, then capture, at minimum:

| File | Screen |
|---|---|
| `splash.png` | Splash |
| `onboarding.png` | Onboarding |
| `login.png` | Login |
| `signup.png` | Sign Up |
| `home.png` | Home |
| `select-service.png` | Create Order — Select Service (the real name of the "Services"/"Service Details" step — there is no separate top-level Services catalog screen) |
| `create-order-bag-items.png`, `create-order-schedule.png`, `create-order-review.png` | The remaining 3 Create Order steps |
| `orders.png` | Orders (history) |
| `tracking.png` | Order detail / tracking timeline |
| `notifications.png` | Notifications |
| `profile.png` | Profile |
| `settings.png` | Profile → Security or Language (Profile & Settings is one feature; there is no separate "Settings" route) |
| `responsive-desktop.png` / `responsive-mobile.png` | Any screen above, at a wide vs. narrow viewport |
| `loading.png` | Any screen mid-fetch |
| `empty-state.png` | e.g. Addresses or Orders with no data yet |
| `error-state.png` | Any screen with the network disconnected |

Once captured, embed them in the README's [Application Preview](../../README.md#application-preview)
section and remove this status note.

## Demo GIF

Not yet recorded, for the same reason as above — this session's browser
automation tooling (both the sandboxed browser pane and the Claude-in-Chrome
extension) was unavailable for capture. Once the app is running against a
real backend, a short (~20–30s) recording of launch → login → browse →
create order → track order demonstrates the real user journey; save it as
`docs/screenshots/demo.gif` and embed it near the top of the README.
