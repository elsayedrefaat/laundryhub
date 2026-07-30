# Screenshots — Status

Honest status of the requested screenshot set, and exactly how to finish it.
Nothing in this repository presents a mockup or placeholder as a real
screenshot — this file exists so any gap is documented instead of hidden.

## Current status: every requested screen captured except Dashboard (which doesn't exist)

Three sources contributed to this set, each verified by opening and
inspecting the files directly (real content, no PII/secrets, no
placeholders) before they were embedded in the README:

- **An earlier session** ran the real app (`flutter run -d chrome`) but only
  reached Splash/Login before its `.env` held non-functional placeholder
  Supabase credentials — those two captures were superseded below.
- **The project owner** ran the app via its guest/anonymous sign-in path
  and supplied screenshots of the full Create Order flow, Orders/Tracking,
  and Profile.
- **The project owner**, on a real device, separately captured Home and
  Notifications — signed in under their own name rather than as a guest
  (visible in `home.png`'s "Welcome back, elsayed refaat"), which is why
  those two look slightly different in style (real status bar, real device
  chrome) from the others. Not a privacy issue — it's the author's own name
  on their own portfolio project — just noted here for consistency.

| File | Screen | Status |
|---|---|---|
| [`splash.jpg`](splash.jpg) | Splash | ✅ verified, embedded in README |
| [`onboarding.jpg`](onboarding.jpg) | Onboarding | ✅ verified, embedded in README |
| [`login.jpg`](login.jpg) | Login | ✅ verified, embedded in README |
| [`home.png`](home.png) | Home | ✅ verified, embedded in README — real device capture, post-bug-fix (see below) |
| [`select-service.jpg`](select-service.jpg) | "Services" — Create Order step 1. There is no separate top-level Services catalog screen; this is the real equivalent. | ✅ verified, embedded in README |
| [`create-order-bag-items.jpg`](create-order-bag-items.jpg) | Create Order step 2 (bag size) | ✅ verified, embedded in README |
| [`create-order-schedule.jpg`](create-order-schedule.jpg) | Create Order step 3 (pickup/delivery date & time) | ✅ verified, embedded in README |
| [`create-order-review.jpg`](create-order-review.jpg) | Create Order step 4 (review, top) | ✅ verified, embedded in README |
| [`create-order-review-totals.jpg`](create-order-review-totals.jpg) | Create Order step 4 (review, scrolled to subtotal/shipping/tax/total) | ✅ verified — reference copy; README embeds `create-order-review.jpg` for this step |
| [`order-placed.jpg`](order-placed.jpg) | Order-placed confirmation modal | ✅ verified, embedded in README |
| [`tracking.jpg`](tracking.jpg) | "Order Details" / "Tracking" — the Orders tab's live-tracking timeline. One screen covers both requested names; there's no separate detail-only view. | ✅ verified, embedded in README |
| [`profile.jpg`](profile.jpg) | Profile | ✅ verified, embedded in README |
| [`notifications.png`](notifications.png) | Notifications | ✅ verified, embedded in README |

**`dashboard.png` intentionally does not exist:** this application has no
admin/analytics Dashboard screen — the client has no admin-facing UI at all
(see [`ROADMAP.md`](../../ROADMAP.md)). No screenshot of it will ever be
real, so none is faked.

## The Home overflow bug — found, fixed, and re-verified with a real screenshot

An earlier capture of Home (`home.jpg`, since deleted) showed a live
Flutter debug-mode overflow banner ("RIGHT OVERFLOWED BY 24 PIXELS") on the
right edge of the Active Order card, next to the "IN PROGRESS" status
badge — a real `RenderFlex` overflow, not a screenshot artifact. Fixed in
[`lib/features/home/presentation/widgets/active_order_section.dart`](../../lib/features/home/presentation/widgets/active_order_section.dart):
the order-number/pickup-time text column is now wrapped in `Expanded` with
`maxLines: 1` + `TextOverflow.ellipsis` on both lines. Verified after the
fix: `flutter analyze` → 0 issues, `flutter test` → 131/131 passing,
`dart format` → clean. `home.png` (the current, embedded screenshot) was
captured **after** this fix and confirms the "IN PROGRESS" badge now
renders cleanly with no overflow.

## Confirmed: guest sign-in alone was enough

The full flow (Create Order, Orders/Tracking, Profile) was reachable via
the app's guest/anonymous sign-in path — no evidence a fully-provisioned
Supabase project with `seed.sql` applied was required beyond that. This is
looser than an earlier version of this file assumed; loosen your own setup
expectations accordingly if you're reproducing this.

## What's confirmed reachable without any backend setup at all

`Supabase.initialize()` only needs syntactically-valid, non-empty strings
to boot the app (confirmed in `lib/main.dart`) — it doesn't validate
connectivity until a real network call is made. Confirmed reachable this
way: Splash, Onboarding, Login/Sign Up, and a naturally-occurring error
state (any screen that tries to fetch data against a placeholder host hits
the app's own `ErrorState` widget).

## Still open (nice-to-have, not part of the original required list)

| File | Screen |
|---|---|
| `signup.png` | Sign Up |
| `settings.png` | Profile → Security or Language (there is no separate "Settings" route) |
| `responsive-desktop.png` / `responsive-mobile.png` | Any captured screen, at a wide vs. narrow viewport |
| `loading.png` | Any screen mid-fetch |
| `empty-state.png` | e.g. Addresses or Orders with no data yet |
| `error-state.png` | Any screen with the network disconnected |

## Demo GIF

Not yet recorded. A short (~20–30s) recording of launch → login → browse →
create order → track order demonstrates the real user journey; save it as
`docs/screenshots/demo.gif` and embed it near the top of the README.
