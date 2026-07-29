# Spacing

`AppSpacing` — [`lib/design_system/spacing/app_spacing.dart`](../../lib/design_system/spacing/app_spacing.dart)

A 4pt-based scale, confirmed across every production screen's `Space`,
`Space 2`–`Space 5`, `Spacing/Gap/XS`, and `Spacing/Padding/S` tokens.

| `AppSpacing` constant | Value | Figma source token(s) |
|---|---|---|
| `space4` | 4 | `Space` |
| `space8` | 8 | `Space 2` / `Spacing/Gap/XS` / `Spacing/Padding/S` |
| `space12` | 12 | `Space 3` |
| `space16` | 16 | `Space 4` |
| `space20` | 20 | `Space 5` |

## EdgeInsets helpers

Each raw value also has a ready-made `EdgeInsets`:

- `horizontal4`...`horizontal20` — `EdgeInsets.symmetric(horizontal: spaceN)`
- `vertical4`...`vertical20` — `EdgeInsets.symmetric(vertical: spaceN)`
- `all4`...`all20` — `EdgeInsets.all(spaceN)`
- `pagePadding` — the standard 16px screen margin (confirmed on the Home screen,
  where every top-level content frame is inset 16px on each side); an alias for
  `horizontal16`, kept as its own name so the *intent* ("this is the page margin")
  reads at the call site.

`EdgeInsetsGeometry` supports `+`, so asymmetric padding composes from two
constants instead of a new literal — e.g. the `px-16 py-12` pattern repeated
across the Service, Bag, and Special-item cards in Figma:

```dart
padding: AppSpacing.horizontal16 + AppSpacing.vertical12,
```

## Rule

Never write a raw `EdgeInsets`/pixel literal in application code — always build
from an `AppSpacing` constant, even if that means adding a new one here first.
