# Shadows

`AppShadows` — [`lib/design_system/shadows/app_shadows.dart`](../../lib/design_system/shadows/app_shadows.dart)

Figma defines exactly **two** named shadow effects across the production
screens — no numeric scale, so both are exposed as semantic tokens rather than
size-based names.

| `AppShadows` constant | Figma token | Color | Blur | Usage |
|---|---|---|---|---|
| `card` | `Cards Shadow` | `#00000014` (~8% black) | 20 | Selectable/interactive card surfaces — service cards, bag-size cards, special-item rows |
| `decorative` | `Non Clickable` | `#0000000F` (~6% black) | 10 | Decorative, non-interactive surfaces — e.g. the Home screen's promo banner |

Both use `offset: (0, 0)` and `spread: 0` in Figma — a centered, spread-less
blur, which is why neither is exposed as a configurable parameter.

## Fidelity note

Some component exports (e.g. the Service Card, Small Bag) render their inline
CSS shadow at a smaller blur radius (10) with the `card` token's ~8% alpha,
rather than matching either named style exactly. This is consistent with those
instances being nested inside a resized component frame in Figma — a
non-uniform scale transform shrinks an effect's blur radius in the flattened
export without changing its color/alpha. The named variable (`Cards Shadow`,
blur 20) is treated as the token's authoritative, unscaled definition; the
scaled-down inline value is an artifact of that specific instance's placement,
not a second token.

## Dark theme

Deferred to `AppTheme`. Drop shadows read poorly on dark surfaces, and
Material 3's dark theme guidance favors a surface-tint elevation overlay over
a literal shadow — whether that means dimming these values, replacing them, or
omitting them per `Brightness` is `AppTheme`'s decision to make once a dark
design actually exists, not something to pre-guess here.
