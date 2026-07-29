# Radius

`AppRadius` — [`lib/design_system/radius/app_radius.dart`](../../lib/design_system/radius/app_radius.dart)

| `AppRadius` constant | Value | Figma source token | Seen on |
|---|---|---|---|
| `radius8` | 8 | `CornerRadias 2` | Buttons |
| `radius12` | 12 | `CornerRadias 3` | Chips, time-slot selectors |
| `radius16` | 16 | `CornerRadias 4` | Default card radius (service/bag cards, icon chips) |
| `radius20` | 20 | `CornerRadias 5` | Larger cards (Bag & Items step) |
| `radius24` | 24 | `CornerRadias 6` | Orders screen cards |
| `radiusFull` | 999 | `CornerRadias 9` | Pills, bottom-nav item, stepper's circular buttons |

Each has a matching `BorderRadius` (`circular8`...`circularFull`) for direct use on
`BoxDecoration.borderRadius`, `ClipRRect.borderRadius`, etc. — never write
`BorderRadius.circular(...)` with a raw number in application code.

`radiusFull` (999) is not a literal pixel radius — it's the standard CSS/Figma
trick of using a value larger than half the element's height, so the corners
always resolve to a full stadium or circle regardless of the element's actual size.

**Excluded:** the Component Preview page's `Radius/M` (8) and `Radius/XL` (12) —
same numeric values as `radius8`/`radius12` coincidentally, but sourced from the
unused orange token set, not cited as this system's source of truth.
