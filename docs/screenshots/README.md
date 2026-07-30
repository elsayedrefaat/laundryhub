# Screenshots — Status

Honest status of the requested screenshot set, and exactly how to finish it.
Nothing in this repository presents a mockup or placeholder as a real
screenshot — this file exists so any gap is documented instead of hidden.

## Current status: 11 real screenshots captured and verified, 1 excluded, 1 open

Two sessions contributed to this set:

- **An earlier session** ran the real app (`flutter run -d chrome`, local
  Flutter SDK at `E:\flutter`) and drove it with genuine input over the
  Chrome DevTools Protocol, but only reached Splash/Login before its `.env`
  held non-functional placeholder Supabase credentials — those two captures
  were later superseded by the project owner's.
- **The project owner** then ran the app via its guest/anonymous sign-in
  path and supplied screenshots of the full flow directly (pasted into
  chat, saved to `docs/screenshots/` as JPEGs). **This session** (not the
  one that captured them) opened and visually inspected all 12 of the
  resulting files directly — confirmed real, non-fabricated app content,
  checked for exposed PII/secrets (none — the account is a guest, addresses
  shown are generic test labels like "Home, 165 Almaza" / "Work, New Cairo",
  not identifiable third-party data), and found one genuine rendering bug
  (below). What's still unverified: exactly what backend/auth state
  produced this data — see the caveat below before assuming "guest sign-in
  alone, no setup" is a fully documented, repeatable path.

| File | Screen | Status |
|---|---|---|
| [`splash.jpg`](splash.jpg) | Splash | ✅ verified, embedded in README |
| [`onboarding.jpg`](onboarding.jpg) | Onboarding | ✅ verified, embedded in README |
| [`login.jpg`](login.jpg) | Login | ✅ verified, embedded in README |
| [`select-service.jpg`](select-service.jpg) | "Services" — Create Order step 1. There is no separate top-level Services catalog screen; this is the real equivalent. | ✅ verified, embedded in README |
| [`create-order-bag-items.jpg`](create-order-bag-items.jpg) | Create Order step 2 (bag size) | ✅ verified, embedded in README |
| [`create-order-schedule.jpg`](create-order-schedule.jpg) | Create Order step 3 (pickup/delivery date & time) | ✅ verified, embedded in README |
| [`create-order-review.jpg`](create-order-review.jpg) | Create Order step 4 (review, top) | ✅ verified, embedded in README |
| [`create-order-review-totals.jpg`](create-order-review-totals.jpg) | Create Order step 4 (review, scrolled to subtotal/shipping/tax/total) | ✅ verified — reference copy; README embeds `create-order-review.jpg` for this step |
| [`order-placed.jpg`](order-placed.jpg) | Order-placed confirmation modal | ✅ verified, embedded in README |
| [`tracking.jpg`](tracking.jpg) | "Order Details" / "Tracking" — the Orders tab's live-tracking timeline. One screen covers both requested names; there's no separate detail-only view. | ✅ verified, embedded in README |
| [`profile.jpg`](profile.jpg) | Profile | ✅ verified, embedded in README |
| [`home.jpg`](home.jpg) | Home | ⚠️ real bug captured — **excluded** from README, see below |

**Still missing:** `notifications.png` (Notifications) — not among the
images supplied.

## The bug in home.jpg — now fixed in code, screenshot needs a re-take

`home.jpg` shows a live Flutter debug-mode overflow banner ("RIGHT
OVERFLOWED BY 24 PIXELS") on the right edge of the Active Order card, next
to the "IN PROGRESS" status badge — a real `RenderFlex` overflow, not a
screenshot artifact. **Fixed this session** in
[`lib/features/home/presentation/widgets/active_order_section.dart`](../../lib/features/home/presentation/widgets/active_order_section.dart):
the order-number/pickup-time text column is now wrapped in `Expanded` with
`maxLines: 1` + `TextOverflow.ellipsis` on both lines, so long content
truncates instead of overflowing into the badge. Verified after the fix:
`flutter analyze` → 0 issues, `flutter test` → 131/131 passing,
`dart format` → clean. The screenshot itself is unchanged (still shows the
pre-fix bug) — that's why it's excluded from the README gallery rather than
shown fixed when it isn't yet. Re-run the app and re-capture `home.jpg` to
close this out.

## Caveat on the project-owner-supplied screenshots

They arrived as pasted chat images, not files with recoverable original
metadata, so their exact capture conditions (Supabase project state,
whether migrations/seed were applied, or whether guest sign-in alone was
enough) aren't independently confirmed by either session — only what the
project owner described. If "guest sign-in, no other setup" holds up under
a fresh test, the "requires a fully provisioned backend" framing below is
stricter than reality and worth loosening next time this app is run.

## What's confirmed reachable without any backend setup

`Supabase.initialize()` only needs syntactically-valid, non-empty strings
to boot the app (confirmed in `lib/main.dart`) — it doesn't validate
connectivity until a real network call is made. Confirmed reachable this
way: Splash, Onboarding, Login/Sign Up, and a naturally-occurring error
state (any screen that tries to fetch data against a placeholder host hits
the app's own `ErrorState` widget).

## What was assumed to require a real backend

Home, Create Order, Orders/Tracking, Notifications, and Profile/Settings
all render real fetched data. The project owner's screenshots show this is
reachable via guest sign-in (see the caveat above on how, exactly). There is
no admin/analytics **Dashboard** screen in this application — the client
has no admin-facing UI yet (see [`ROADMAP.md`](../../ROADMAP.md)) — so no
`dashboard.png` will ever be a real screenshot of this app.

## How to finish the set

```bash
flutter run -d chrome
```

Sign in as a guest, then capture, in priority order:

| File | Screen |
|---|---|
| `home.png` | Home — **re-capture after the overflow fix above** |
| `notifications.png` | Notifications (bell icon on Home) |
| `signup.png` | Sign Up |
| `settings.png` | Profile → Security or Language (there is no separate "Settings" route) |
| `responsive-desktop.png` / `responsive-mobile.png` | Any captured screen, at a wide vs. narrow viewport |
| `loading.png` | Any screen mid-fetch |
| `empty-state.png` | e.g. Addresses or Orders with no data yet |
| `error-state.png` | Any screen with the network disconnected |

Once captured, add `home.png`/`notifications.png` to the README's
[Application Preview](../../README.md#application-preview) gallery.

## Demo GIF

Not yet recorded. A short (~20–30s) recording of launch → login → browse →
create order → track order demonstrates the real user journey; save it as
`docs/screenshots/demo.gif` and embed it near the top of the README.
