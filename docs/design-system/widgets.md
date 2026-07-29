# Reusable Widgets

Built incrementally, only when a screen genuinely needed them (per the
project's "theme evolves naturally" approach) — first introduced while
implementing the Home screen.

## `AppButton`
[`lib/design_system/widgets/app_button.dart`](../../lib/design_system/widgets/app_button.dart)

```dart
AppButton(label: 'Schedule Pickup', expand: true, icon: someIcon, onPressed: () {});
AppButton(label: 'Claim Now', variant: AppButtonVariant.tinted, onPressed: () {});
```

Two variants only (`solid`, `tinted`) — see `AppButtonVariant` doc comments
for why the full Figma theme/type/size/state matrix isn't built upfront.
`tinted`'s tap target is expanded to 48×48dp invisibly (see Accessibility
notes below); its visible size still matches Figma exactly.

## `AppCard`
[`lib/design_system/widgets/app_card.dart`](../../lib/design_system/widgets/app_card.dart)

The standard surface/border/radius/shadow card. `fullWidth: true` by
default; pass `false` for a card sized to its content (e.g. an item inside
a horizontally-scrolling list — a fixed `double.infinity` width there
throws an unbounded-width layout error).

## `StatusBadge`
[`lib/design_system/widgets/status_badge.dart`](../../lib/design_system/widgets/status_badge.dart)

Takes a generic `AppStatusTone` (`success`/`warning`/`error`/`info`), not a
feature-specific status enum — kept decoupled from Home's `OrderStatus` so
it's reusable for any future status badge. Only `success` is Figma-confirmed
today.

## `OrderProgressBar`
[`lib/design_system/widgets/order_progress_bar.dart`](../../lib/design_system/widgets/order_progress_bar.dart)

Renders Figma's order-progress bar as a single track+fill (see the fidelity
note in the file — Figma's second "buffer" layer is fully occluded by the
fill layer at identical size/position, so it's not reproduced as a second
data-bound value).

## `BottomNavBar`
[`lib/design_system/widgets/bottom_nav_bar.dart`](../../lib/design_system/widgets/bottom_nav_bar.dart)

The floating pill nav bar (Home/Orders/Profile). Each tab is `Expanded`
inside the bar's `Row`, not sized to its own content — a content-sized item
is roughly square, and `AppRadius.circularFull` on a roughly-square box
renders as a circle that clips the label out of the active tint (found via
on-device verification, not just static review). `Expanded` guarantees each
item is a wide rectangle, so the full rounding renders as a proper pill.

## `LoadingState` / `ErrorState` / `EmptyState`
[`lib/design_system/widgets/loading_state.dart`](../../lib/design_system/widgets/loading_state.dart),
[`error_state.dart`](../../lib/design_system/widgets/error_state.dart),
[`empty_state.dart`](../../lib/design_system/widgets/empty_state.dart)

Generic, feature-agnostic placeholders for a Cubit's loading/error state or
an empty data section. None of these states are designed anywhere in
Figma, so each uses a built-in Material icon per the Icon Policy's
fallback rule, documented in `icons.md`.

## `StepProgressIndicator`
[`lib/design_system/widgets/step_progress_indicator.dart`](../../lib/design_system/widgets/step_progress_indicator.dart)

The 4-step header shared by every Create Order screen (Service → Bag &
Items → Schedule → Review). Simplified from Figma by one detail: the active
step's circle omits a faint decorative halo ring behind it (minor,
non-structural approximation — see the file's doc comment).

## `SelectableCard`
[`lib/design_system/widgets/selectable_card.dart`](../../lib/design_system/widgets/selectable_card.dart)

The selectable-tile pattern shared by Create Order's service and bag-size
choices — icon, title, subtitle, with a tinted-background/primary-border
selected state.

## `QuantityStepper`
[`lib/design_system/widgets/quantity_stepper.dart`](../../lib/design_system/widgets/quantity_stepper.dart)

A pill-shaped decrement/count/increment control, used by the Bag & Items
step's special-item rows. Buttons disable (rather than hide) at `min`/`max`.

## `AppIcon` / `AppIcons`
See [icons.md](icons.md).

## Feature-scoped widgets (not listed here)

Widgets used by only one feature (e.g. Profile's `ProfileHeader`,
`ProfileStatsCard`, `ProfileSectionCard`, `ProfileMenuRow`, or Create
Order's `PromoCodeField`, `DateChip`, `ScheduleSection`) live under that
feature's own `presentation/widgets/` folder instead of `design_system/`,
and aren't duplicated in this doc — this file covers only the
cross-feature shared component library. Promote a feature-scoped widget
here if a second feature ever needs it.

## Accessibility

- `AppButton`'s `tinted` variant and every `BottomNavBar` tab expand their
  tap target to 48×48dp via `ConstrainedBox`/`Expanded` sizing, without
  changing what's visually rendered.
- All text flows through `AppTypography`, which uses unconstrained
  `TextStyle.fontSize` — Flutter scales it automatically with the user's
  system text-scale setting; no widget here disables or clamps that.
- Icons that are purely decorative (sitting beside a text label that
  already conveys meaning) pass no `semanticLabel`; the notifications bell
  (`AppIcon` inside `IconButton`) passes one since it has no adjacent label.
