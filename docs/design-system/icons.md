# Icons

`AppIcons` (paths) + `AppIcon` (render widget) — [`lib/design_system/icons/app_icons.dart`](../../lib/design_system/icons/app_icons.dart)

Per the Icon Policy: the Figma icon libraries are the primary source. Icons are
exported as SVG, only for the screen currently being built (not the whole
library up front), stored under `assets/icons/<area>/`, and referenced only
through `AppIcons` constants — never a raw asset path in a widget.

Two visual systems exist in the source file and are exported/used differently:

- **Monochrome UI icons** (notification, location, chevron, nav icons) — a
  single-color glyph, exported with a neutral fill and recolored at the call
  site via `AppIcon(..., color: AppColors.x)`.
- **Multi-color illustrations** (the waving hand, the service-category icons,
  the promo banner's gift graphic) — bespoke, multi-path artwork. Rendered
  with `color: null` so the original artwork shows unmodified.

## Icon Mapping — Home screen

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Greeting wave | Figma (bespoke asset, node `329:3814`) | `waving_hand.svg` | Not in the systematic icon library — a one-off authored illustration; exported directly since Figma explicitly designed it for this exact use. |
| Notifications bell | Figma Icons library (node `33:58957`) | `notification.svg` | |
| Location pin | Figma Icons library, `location-01` (node `33:59601`) | `location.svg` | |
| Location dropdown chevron | Figma Icons library, `arrow-down-01-round` (node `33:58950`) | `chevron_down.svg` | |
| Promo banner CTA icon ("Clime Now") | **Flutter fallback** — `Icons.rocket_launch_outlined` | — | The Figma layer (`fluent:rocket-20-regular`) has no resolvable vector in the file — `get_design_context` returned an empty node with no asset. Searched the Figma Icons library (`33:21180`) for a rocket/launch icon; none exists. `Icons.rocket_launch_outlined` is the closest visual and semantic match (outline style, matching the rest of the app's icon weight). |
| Schedule Pickup button icon | Figma Icons library, `Huge-icon/interface/solid/add-circle` (node `33:57080`) | `add_circle_solid.svg` | Solid style used because Figma explicitly uses solid here (policy exception for filled icons). |
| Active Order icon | Figma, service-illustration asset (node `82:163`) | `laundry_machine.svg` | Multi-color illustration, not part of the monochrome Icons library. |
| Quick Reorder — "Wash & Iron" | Figma, service-illustration asset (node `70:311`) | `wash_and_iron.svg` | |
| Quick Reorder — "Iron only" | Figma, service-illustration asset (node `70:321`) | `iron_only.svg` | |
| Ad banner illustration | Figma, decorative asset (node `70:165`) | `promo_gift.svg` | |
| Bottom nav — Home | Figma Icons library (node `329:4262`) | `nav_home_outline.svg` | Figma exports separate fill/outline assets for active/inactive, but both are the identical path with only the baked fill color differing — since `AppIcon` recolors via `colorFilter` regardless, a second asset would be a pure duplicate. One outline asset, tinted per active state, is used instead (also needed for Orders/Profile, which have no fill variant at all). |
| Bottom nav — Orders | Figma Icons library, `huge-icon/education/outline/files` (node `33:32044`) | `nav_orders.svg` | Figma's actual Orders-tab icon is an unresolvable nested instance-swap reference; substituted with the closest library icon (a files/folder outline) rather than guessing at a non-existent export. |
| Bottom nav — Profile (no photo) | Figma Icons library, `user-circle` outline variant (node `33:23147`) | `nav_profile_placeholder.svg` | Figma's mockup shows a real photo placeholder, not an icon. This is the fallback avatar for when no user photo is available — see the Home screen's "missing states" gap analysis. |

## Icon Mapping — Orders screen

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Order type icon | Figma, bespoke asset (node `329:4174`) | `truck.svg` | |
| Timeline "completed" checkmark | Figma, bespoke asset (node `329:4192`) | `timeline_check.svg` | Same asset reused for every completed step, matching Figma (both completed steps reference the identical source image). |
| Live-tracking pin | Figma, bespoke asset (node `329:4213`) | `tracking_pin.svg` | |
| Live-tracking preview photo | Figma raw image (node `329:4253`) | `assets/images/orders/live_tracking_placeholder.png` | **Design gap, documented assumption:** this is a static photo in Figma standing in for what a real build would show as a live map/GPS view — a backend- and maps-SDK-dependent feature that doesn't exist yet. Bundled as a static placeholder image to preserve visual fidelity now; must be replaced with a real map integration (e.g. `google_maps_flutter`) once live location data exists. Not logged as code technical debt (no shortcut in the code itself — the image genuinely is Figma's content), but flagged here as a known functional gap. |
| Bottom nav — Home (Orders screen instance) | Figma Icons library, `home-03` (node not exported) | *(reused shared `nav_home_outline.svg`)* | **Documented assumption:** Figma's own Orders-screen copy of the nav bar uses a different Home icon (`home-03`) than the Home screen's copy of the same component (`Home fill`/`Home outline`) — an inconsistency between two instances of what should be one shared component. Since `BottomNavBar` is one shared, reusable widget, it renders identically everywhere using the Home screen's icon rather than forking per-screen variants of the "same" nav bar. |

### Font-family assumption (not an icon, but a substitution of the same kind)

Both Home (`Ready to freshen up...` in Cairo) and Orders (`Express Logistics` /
`LIVE TRACKING` in Manrope) contain Figma text layers set to a font other than
this app's two established families (Nunito/Cairo). Both are treated as
Figma authoring inconsistencies (most likely leftover from a copy-pasted
template component) rather than intentional design, and are rendered in
Nunito/Cairo via `AppTypography` instead of introducing a third font family
app-wide for one or two mislabeled layers.

## Icon Mapping — Create Order: Select Service

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Back button | Figma Icons library, `arrow-left-01-round` (node `82:487`) | `back_arrow.svg` | |
| Service: Wash & Iron | Figma, service-illustration asset (reused from Home) | `wash_and_iron.svg` | |
| Service: Iron Only | Figma, service-illustration asset (reused from Home) | `iron_only.svg` | |
| Service: Dry Clean | Figma, service-illustration asset (node `229:2541`) | `dry_clean.svg` | |
| Service: Special Care | Figma, service-illustration asset (node `229:2568`) | `special_care.svg` | |

**Content gap, documented assumption:** the Select Service frame this app screen
is built from (node `82:283`) has its 4 service cards still showing
unfinished placeholder text ("Pickup Today 6:00 PM" / "Order #LX-9630" —
copy-pasted from the Active Order card, never customized). A **different,
finished duplicate** of the same screen exists in the file (instance
`229:3490`) with real content: **Wash & Iron / Cleaned & Pressed**, **Iron
Only / Crisp finishing**, **Dry Clean / Professional care**, **Special Care
/ Delicate fabrics**. That finished content is used as the source of truth
instead of the unfinished frame, per the Design Gap Policy (use the closest
real design-language match rather than inventing new copy).

## Icon Mapping — Create Order: Bag & Items

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Bag size icon (all 3 sizes) | Figma, service-illustration asset, `Laundry Room - iconSvg.co` | `laundry_bag.svg` | Same icon reused for Small/Medium/Large per Figma (only price/subtitle differ). |
| Special items / Add-special header | Reused `add_circle_solid.svg` | — | |

## Icon Mapping — Shared across all four Create Order steps

Documented once here (retroactively covering Select Service and Bag & Items
too, where these same two icons appear but weren't yet logged) rather than
repeated per screen, since both come from one shared reusable widget
(`StepProgressIndicator` and `AppButton`'s `trailingIcon` slot), not
screen-specific content.

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Step indicator — completed-step checkmark | **Flutter fallback** — `Icons.check` | — | Figma's step indicator uses a bespoke checkmark glyph baked into the completed-circle graphic; no separate exportable vector exists for it in the Icons library. `Icons.check` at the same size/weight is the closest match and is recolored via the same `AppColors.textInverse` used everywhere else. |
| "Continue to next step" button trailing arrow (Select Bag / Schedule Pickup / Review Order) | **Flutter fallback** — `Icons.arrow_forward_rounded` | — | Figma's CTA buttons use a rounded arrow glyph from a Huge Icons set not present in this file's own Icons library page. `Icons.arrow_forward_rounded` matches the rounded-stroke style already established by the rest of the app's Flutter-fallback icons. |

## Icon Mapping — Create Order: Schedule

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Back button | Reused `back_arrow.svg` (see Select Service) | — | |

No other new icons — this screen is all date/time chips built from typography and
color tokens (`DateChip`, `TimeSlotChip`), plus the shared step indicator and
CTA arrow documented above.

## Icon Mapping — Create Order: Review

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Back button | Reused `back_arrow.svg` (see Select Service) | — | |
| Delivery Address card icon | Figma Icons library, `location-01` (reused from Home) | `location.svg` | |
| Service/bag/special-item row icon | Reused `laundry_bag.svg` (see Bag & Items) | — | Figma's Review row icon is the same bag illustration used on the Bag & Items step; special-item rows reuse it too rather than sourcing a per-item icon, since Figma's own Review mock does the same. |
| Promo code "Applied" success mark | **Flutter fallback** — `Icons.check_circle` | — | Figma shows a filled green checkmark badge on the applied promo field; no matching vector exists in the Icons library export. `Icons.check_circle` at `AppColors.successStrong` reproduces the same shape/color. |
| Confirm button trailing icon | **Flutter fallback** — `Icons.check_circle_outline` | — | Same reasoning as the promo checkmark above — Figma's Confirm CTA icon isn't a resolvable library vector; the outline variant of the same Material icon is used to distinguish it from the filled "Applied" mark. |

## Icon Mapping — Profile screen

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Back button | Reused `back_arrow.svg` (see Select Service), tinted `AppColors.primary` | — | Figma's Profile back button uses a differently-named source icon (`arrow-right-02-round`, rotated 180°) than the Create Order flow's back button (`arrow-left-01-round`) — both resolve to the same leftward-arrow glyph, so the existing asset is reused rather than exporting a redundant duplicate, per the Icon Policy. |
| Avatar (no photo) | Reused `nav_profile_placeholder.svg` (see Home) | — | No photo asset exists in Figma or the app (see the Home screen's icon table for the same reasoning) — reused inside a circular frame instead of inventing a new placeholder treatment. |
| Orders stat count | Figma, `Huge-icon/files and folder/outline/file` (node `413:2299`, green instance) | `file.svg`, tinted `AppColors.success` | Same base icon as "Order history" below — Figma uses two differently-colored instances of the identical vector; one export, tinted per call site, avoids a duplicate asset. |
| Membership stat | Figma, `Huge-icon/finance and payment/solid/gold` (node `413:2266`) | `gold_medal.svg` | Exported fill (`#FFAA00`) matches `AppColors.warning` exactly — rendered as a semantic-tinted icon rather than a fixed-color illustration, so it repaints if `warning` ever changes. |
| Next-pickup stat | Figma, `calendar-03` (node `413:2303`) | `calendar.svg` | Exported fill (`#EE453F`) matches `AppColors.error` exactly — same semantic-tint treatment as the gold medal above. |
| Edit profile | Figma Icons library, `pencil-edit-02` (node `33:22776`) | `pencil_edit.svg` | |
| Saved addresses | Reused `location.svg` (see Home) | — | Figma's Profile instance (node `33:22829`) is the same `location-01` icon already exported for Home's pickup-location row — a different node id, identical icon. |
| Payment methods | Figma Icons library, `payment-02` (node `33:22155`) | `payment.svg` | |
| Order history | Figma, `Huge-icon/files and folder/outline/file` (node `33:36325`, dark instance) | `file.svg`, tinted `AppColors.textBlack` | See the Orders stat row above — same shared asset. |
| Help & support | Figma Icons library, `huge-icon/interface/outline/help` (node `33:40120`) | `help.svg` | |
| Notifications | Reused `notification.svg` (see Home) | — | Figma's Profile instance (`Huge-icon/device/outline/notification 01`, node `33:28322`) is the same bell icon already exported for Home. |
| Language | Figma Icons library, `globe-02` (node `33:25760`) | `globe.svg` | |
| Security | Figma Icons library, `security-check` (node `33:23047`) | `security_check.svg` | |
| Row navigation chevron (every row above) | Figma Icons library, `arrow-right-02-round` (node `33:23715`) | `chevron_right.svg` | The same source component as the back button, at its un-rotated orientation — exported once and reused for every row's trailing arrow. |

## Icon Mapping — Order Detail (Live tracking / Completed / Cancelled)

Source: a plain reference mockup image (not a Figma frame/node) — every icon
below is therefore a **Flutter fallback** per the Icon Policy's non-Figma
path, not a Figma substitution.

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Delivered status banner | **Flutter fallback** — `Icons.check` | — | No Figma node exists for this screen; a plain checkmark in a solid `AppColors.successStrong` circle matches the mockup's green check badge. |
| Cancelled status banner | **Flutter fallback** — `Icons.close` | — | Same circle-badge treatment as Delivered, tinted `AppColors.error`. |
| Star rating (1–5) | **Flutter fallback** — `Icons.star` / `Icons.star_border` | — | No rating component exists anywhere else in the app to reuse; Material's filled/outline star pair is the standard rating-input idiom and needs no further explanation at the point of use. |
| Live tracking hero map | Reused `assets/images/orders/live_tracking_placeholder.png` (see Orders screen table above) | — | Same static placeholder image, shown larger with the ETA pill repositioned top-left instead of the inline tile's centered "LIVE TRACKING" pill. |
| Receipt / Need help / back button | Reused `profileFile`-adjacent reasoning n/a — back button reuses `back_arrow.svg`; "Need help" row reuses `profileHelp.svg` (see Profile screen table) | — | No new assets. |

## Icon Mapping — Notifications screen

Source: a plain reference mockup image (not a Figma frame/node).

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| "Laundry is on the way" notification | Reused `notification.svg` (see Home) | — | |
| "Order delivered" notification | **Flutter fallback** — `Icons.check_circle_outline` | — | No Figma source; matches the same delivered-checkmark language used on the Order Detail screen, at a lighter (outline) weight to distinguish a list icon from a full-screen status banner. |
| "Offer expires soon" notification | **Flutter fallback** — `Icons.percent` | — | No Figma source; a percent glyph is the most direct icon for a discount-expiry notice. |
| Unread indicator dot | Plain `Container` (no icon asset) | — | A solid 8px `AppColors.primary` circle, not an SVG asset. |

## Icon Mapping — Edit Profile screen

Source: a plain reference mockup image (not a Figma frame/node).

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Back button | Reused `back_arrow.svg` (see Select Service) | — | |
| Avatar placeholder | Reused `nav_profile_placeholder.svg` (see Home/Profile) | — | Same "no photo" fallback avatar used everywhere else in the app — no separate large-avatar asset exists, so the same icon is scaled up instead of sourcing a duplicate. |
| Avatar edit badge | Reused `pencil_edit.svg` (see Profile screen) | — | Same pencil icon already used for the Profile screen's "Edit profile" row, reused for the avatar's edit affordance rather than exporting a second pencil asset. |

## Icon Mapping — Language / Security / Help & Support screens

Source: a plain reference mockup image (not a Figma frame/node).

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Language row icon | Reused `profileGlobe`/`globe.svg` (see Profile screen) | — | Same globe icon already used for the Profile screen's "Language" row. |
| Selected-language checkmark | **Flutter fallback** — `Icons.check_circle` | — | No Figma source; a filled blue circle-check matches the mockup's selection indicator. |
| Security row icons (all three rows) | Reused `profileSecurityCheck`/`security_check.svg` (see Profile screen) | — | The mockup's shield-checkmark glyph is the same shape as the icon already used for the Profile screen's "Security" row — reused for all three rows rather than sourcing a dedicated shield asset. |
| "Chat with support" icon | Reused `profileHelp`/`help.svg` (see Profile screen) | — | |
| Back buttons (all three screens) | Reused `back_arrow.svg` (see Select Service) | — | |
| Row navigation chevrons | Reused `profileChevronRight`/`chevron_right.svg` (see Profile screen) | — | |

## Icon Mapping — Connection Error state (`ErrorState` widget)

Source: a plain reference mockup image titled "Connection Error" (not a Figma frame/node) — this redesigns the shared `lib/design_system/widgets/error_state.dart`, so these icons apply everywhere `ErrorState` is used, not one screen.

| Purpose | Source | Icon | Notes |
|---|---|---|---|
| Error icon | **Flutter fallback** — `Icons.info_outline` | — | No Figma source; sits inside a new `AppColors.errorSubtle` circular background (see `app_colors.dart`) matching the mockup's pink icon circle. |
| "Try Again" button icon | **Flutter fallback** — `Icons.refresh` | — | No Figma source; a circular-arrows refresh glyph matches the mockup's retry icon, passed into `AppButton`'s existing `icon` slot. |

## Export fidelity note

The first export pass (via the `download_assets` MCP tool) produced bloated
SVGs that embedded the entire ambient parent frame (e.g. Home's full 390×854
background), clipped to the icon's small viewBox. Functionally this still
renders correctly (SVG clips to viewBox by default), but it's wasteful and not
"optimized" — so every icon was re-exported via `node.exportAsync({format:
'SVG'})` through the Figma Plugin API instead, which isolates just the target
node. All files listed above are the clean, re-exported versions.

## Extending this file

Every new icon added to any screen must get a row here (or in a
screen-specific table appended below), citing its Figma source node or the
Flutter-fallback justification, per the Icon Policy.
