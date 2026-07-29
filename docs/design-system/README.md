# Design System

Source of truth: the **Laundry-App** Figma file (`A2u2tbgmSYT5RUCkjnAyfS`), **production
screens only** — Home, Orders, Create Order (Select Service / Bag & Items / Schedule /
Review), and Profile. The file's "Component Preview" page uses a different, unused
orange token set left over from a generic UI-kit import and is **not** a source for
any token in this design system.

## Modules

| Module | File | Status |
|---|---|---|
| Colors | [`lib/design_system/colors/app_colors.dart`](../../lib/design_system/colors/app_colors.dart) | ✅ Iteration 1 |
| Typography | [`lib/design_system/typography/app_typography.dart`](../../lib/design_system/typography/app_typography.dart) | ✅ Iteration 2 |
| Spacing | [`lib/design_system/spacing/app_spacing.dart`](../../lib/design_system/spacing/app_spacing.dart) | ✅ Iteration 3 |
| Radius | [`lib/design_system/radius/app_radius.dart`](../../lib/design_system/radius/app_radius.dart) | ✅ Iteration 4 |
| Shadows | [`lib/design_system/shadows/app_shadows.dart`](../../lib/design_system/shadows/app_shadows.dart) | ✅ |
| Icons | [`lib/design_system/icons/app_icons.dart`](../../lib/design_system/icons/app_icons.dart) | ✅ Built with Home |
| Widgets | [`lib/design_system/widgets/`](../../lib/design_system/widgets/) | ✅ Built with Home (grows per screen) |
| Theme (`ThemeData`) | `lib/design_system/theme/` (planned) | ⏳ Not yet needed — see note below |

See each module's doc for its full token table and Figma mapping:
[colors.md](colors.md) · [typography.md](typography.md) · [spacing.md](spacing.md) · [radius.md](radius.md) · [shadows.md](shadows.md) · [icons.md](icons.md) · [widgets.md](widgets.md)

A dedicated `AppTheme`/`ThemeData` assembly hasn't been needed yet — every
widget so far reads tokens directly (`AppColors`, `AppTypography.of(context)`,
etc.) rather than through `Theme.of(context)`. This is intentional per the
"theme evolves naturally, not upfront" approach: build it once a screen
actually needs `Theme.of(context)`-driven values (e.g. a stock Material
component that only accepts theming through `ThemeData`).

## Naming convention

Every token module is an `abstract final class` named `AppXxx` holding only
`static const` members — it can't be instantiated or subclassed, mirroring how
Flutter's own `Colors`/`Icons` classes work.

Two deliberate naming strategies are used, chosen per what actually
distinguishes the tokens in a module:

- **Literal-value naming** (`space16`, `radius16`) for true numeric *scales* —
  spacing and radius — where a token's position on the scale is its defining
  property, and where Figma's own naming is inconsistent about it (the same
  pixel value shows up under different semantic names in different places,
  e.g. `Space 3` and `Spacing/Gap/XS` are both `8`). A literal-value name
  removes that ambiguity and lets the scale grow later (`space24`) without
  renaming anything.
- **Semantic naming** (`AppShadows.card`, `AppColors.textPrimary`) for tokens
  distinguished by *purpose*, not position on a scale — colors and shadows.
  Figma defines exactly two shadows and there's no meaningful "shadow24" — what
  matters is *what it's for* (a selectable card vs. a decorative surface), so a
  purpose-based name is the correct one.

`AppTypography` is the one module that isn't an `abstract final class` of
static constants — it's a real, instantiable `ThemeExtension`, because its
whole purpose is to be swapped at runtime (English/Nunito ↔ Arabic/Cairo).
That's a deliberate exception to the pattern, not an inconsistency: every other
module has exactly one fixed value set, so a plain static-const holder is the
simpler, correct shape for them.

## Design Fidelity Review — tokens (Iterations 1–4)

Re-verified 2026-07-12 against the raw Figma extraction, token-by-token:

- **Colors** — every `AppColors` value cross-checked against its source Figma
  variable (see [colors.md](colors.md) for the mapping table). No mismatches found.
- **Typography** — every `AppTypography` size/weight/line-height cross-checked
  against the corresponding `English/Body/…`/`English/Heading/…` Figma font token
  (see [typography.md](typography.md)). No mismatches found.
- **Spacing** — the 4/8/12/16/20 scale matches every `Space`/`Spacing/…` token seen
  across production screens. No mismatches found.
- **Radius** — 8/12/16/20/24/999 matches every `CornerRadias N` token seen across
  production screens. No mismatches found.
- **Shadows** — `card` and `decorative` match Figma's `Cards Shadow` and
  `Non Clickable` named effects exactly (color, blur, offset, spread). One
  fidelity note recorded in [shadows.md](shadows.md): a few component
  instances render a scaled-down version of `card` due to a nested resize
  transform in Figma — the named variable is treated as the authoritative,
  unscaled value.

Checklist items not yet applicable at the token layer (no widgets or screens exist
yet): icon sizing, component dimensions, alignment, touch targets, RTL layout
behavior, dark theme, Material 3 component theming, animations, and interaction
states. These become checkable starting at Iteration 6 (`AppTheme`) and are
re-verified against Figma as each subsequent iteration introduces them.

## Accessibility finding (flagged, not auto-fixed)

Checked WCAG contrast for the color pairs computable today (no widgets exist
yet to check pairs in situ):

- `textPrimary` on `background`/`surface` — high contrast, passes AA/AAA.
- `textSecondary` on `background`/`surface` — ≈5.0:1, passes AA for normal text.
- **`textInverse` (white) on `primary` (`#2B8CEE`) — ≈3.45:1.** This is what
  Figma's button design actually uses (white label on the primary-blue solid
  button). It clears the AA threshold for large text (≥3:1) but falls short of
  the AA threshold for normal-size text (4.5:1) at the button's 16px weight.
  This matches Figma pixel-for-pixel, so it is **not** being changed — this is
  a finding about the source design, not an implementation defect. Flagging
  for the project owner to confirm whether this is an accepted trade-off or
  should be revisited with design.

A full contrast pass over every text/background pairing will happen naturally
as each pairing is actually built in a widget (Iteration 8+), rather than
guessing at combinations that don't exist in the app yet.
