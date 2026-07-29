# Typography

`AppTypography` — [`lib/design_system/typography/app_typography.dart`](../../lib/design_system/typography/app_typography.dart)

Bundled as local variable-font assets (see
[ADR-001](../architecture/ADR-001-font-strategy.md)): **Nunito** for English/LTR,
**Cairo** for Arabic/RTL. Styles carry shape only (family, size, weight, line
height) — never a color — so every style is reusable unchanged under a future dark
theme; color is applied at the point of use via `AppColors`.

## Type scale

Matches the `English/Heading/…` and `English/Body/…` Figma text style tokens
exactly. Letter spacing is `0` across the board, matching every extracted token.

| `AppTypography` field | Figma token | Size | Weight | Line height |
|---|---|---|---|---|
| `headingH5` | `Heading/H5: Bold` | 24 | 700 (Bold) | 1.10 |
| `bodyB1Bold` | `Body/B1: Bold` | 20 | 700 (Bold) | 1.45 |
| `bodyB2Regular` | `Body/B2: Regular` | 18 | 400 (Regular) | 1.45 |
| `bodyB2Bold` | `Body/B2: Bold` | 18 | 700 (Bold) | 1.45 |
| `bodyB3Regular` | `Body/B3: Regular` | 16 | 400 (Regular) | 1.45 |
| `bodyB3Medium` | `Body/B3: Medium` | 16 | 500 (Medium) | 1.45 |
| `bodyB3SemiBold` | `Body/B3: SemiBold` | 16 | 600 (SemiBold) | 1.45 |
| `bodyB3Bold` | `Body/B3: Bold` | 16 | 700 (Bold) | 1.45 |
| `bodyB4Regular` | `Body/B4: Regular` | 14 | 400 (Regular) | 1.45 |
| `bodyB4Medium` | `Body/B4: Medium` | 14 | 500 (Medium) | 1.45 |
| `bodyB4Bold` | `Body/B4: Bold` | 14 | 700 (Bold) | 1.45 |
| `bodyB5Regular` | `Body/B5: Regular` | 12 | 400 (Regular) | 1.45 |
| `bodyB5Medium` | `Body/B5: Medium` | 12 | 500 (Medium) | 1.45 |
| `bodyB5Bold` | `Body/B5: Bold` | 12 | 700 (Bold) | 1.45 |

## Bilingual / RTL

- `AppTypography.english()` — Nunito, used for the LTR/English scale.
- `AppTypography.arabic()` — Cairo, same numeric scale, used for RTL/Arabic.
- `AppTypography.forLocale(locale)` — resolves the right one (`ar` → Cairo, else Nunito).

**Flagged assumption:** Figma defines no distinct Arabic type scale (only one
stray, seemingly unmaintained `Body/B2` token in a different size/font, not a full
parallel set). Arabic therefore reuses the English numeric scale with only the
font family swapped. If real Arabic screens are added to Figma later with their
own sizes, update the shared `_TypeSpec` table (or split it per locale) here first.

## Usage

```dart
final typography = AppTypography.of(context);
Text('Wash & Iron', style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary));
```

`AppTypography.of(context)` falls back to `AppTypography.english()` if no
`ThemeExtension` is registered yet — safe to use ahead of Iteration 6's full
`AppTheme`/locale wiring.
