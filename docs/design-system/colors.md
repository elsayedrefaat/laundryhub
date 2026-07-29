# Colors

`AppColors` — [`lib/design_system/colors/app_colors.dart`](../../lib/design_system/colors/app_colors.dart)

All values are taken from production screens only (Home, Orders, Create Order,
Profile). Figma has some duplicate variable names for the same value (e.g.
`BgSection` and `BgCard` are both `#fefefe`) — those are intentionally represented
as a single `AppColors` constant rather than two, to avoid two names for one value.

| `AppColors` constant | Value | Figma source token(s) |
|---|---|---|
| `primary` | `#2B8CEE` | `ButtonPrimary` |
| `primaryLight` | `#BBCCFF` | `Primary/200` |
| `link` | `#2563EB` | `Colors/Primary/300` (Profile) |
| `textPrimary` | `#13182F` | `TextPrimaryColor` |
| `textSecondary` | `#6F6F6F` | `TextSecondryColor` / `Grey text color` |
| `textInverse` | `#FFFFFF` | `Colours/Text/Inverse` |
| `textDark` | `#28303F` | `Dark` (Profile) |
| `textBlack` | `#2F2F2F` | `Black Text Color` (Profile) |
| `labelPrimary` | `#000000` | `Labels/Primary` (Profile) |
| `iconDefault` | `#161616` | `Icon/icon-default` (Profile) |
| `iconBackground` | `#E9EFFF` | `BgIcon` |
| `iconBackgroundSelected` | `#FEFEFE` | `BgIconSelect` (aliased to `surface`) |
| `background` | `#F8FAFC` | `BgWhite` |
| `surface` | `#FEFEFE` | `BgSection` / `BgCard` |
| `surfaceSelected` | `#E9EFFF` | `BgCardSelect` |
| `surfaceTint` | `#F4F7FF` | `BG white` (Home) — a near-white surface used for a lower-emphasis button/chip sitting on a colored background (e.g. the promo banner's "Clime Now" button) |
| `tap` | `#F2F5F9` | `TapColor` |
| `toggleMinus` | `#DDDDDD` | `ToggleMinus` |
| `border` | `#6F6F6F` | card border color (`border-[#6f6f6f]`) |
| `divider` | `#C5C5C5` | `Grey/500` |
| `borderSubtle` | `#F1F5F9` | Orders screen's vertical timeline divider — a distinct, lighter neutral than `divider`, not an alpha variant of it |
| `disabledTrack` | `#E2E8F0` | Orders screen's future/upcoming timeline step marker |
| `success` | `#43B75C` | `Success/500` (Profile) |
| `successStrong` | `#37954B` | `Success/600` |
| `successSubtle` | `#ECF8EF` | `Success/50` |
| `warning` | `#FFAA00` | `Warning/500` (Profile) |
| `error` | `#EE453F` | `Error/500` (Profile) |

**Explicitly excluded:** the Component Preview page's `Colours/Fill/Brand 1/Default`
(`#FF5C02`) and related orange tokens — confirmed with the project owner to be
unused boilerplate, not part of the real app.

## Extending this file

New colors are additive only — never repurpose an existing constant's meaning.
If a new screen introduces a color not in this table, add it here and to
`AppColors`, citing its Figma source token in the table above.
