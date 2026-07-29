import 'package:flutter/material.dart';

/// Spacing tokens extracted from the Laundry App Figma file's production
/// screens (Home, Orders, Create Order, Profile) — a 4pt-based scale.
///
/// Named after their literal value (e.g. [space16] is `16.0`) rather than
/// semantic sizes like `s`/`m`/`l`. Figma itself mixes both styles across
/// tokens (`Space 3`, `Spacing/Gap/XS`) for the same values, so there is
/// no single semantic naming to map to faithfully — a literal-value name
/// removes that ambiguity and lets the scale grow later (e.g. `space24`)
/// without renaming anything that already exists.
///
/// Every raw value also has ready-made [EdgeInsets] built from it
/// ([horizontal16], [vertical16], [all16]). [EdgeInsetsGeometry] supports
/// `+`, so asymmetric padding composes directly from two of them instead
/// of a fresh literal — e.g. a card using 16px horizontal / 12px vertical
/// padding (a pattern repeated across Service, Bag, and Special-item
/// cards) is `AppSpacing.horizontal16 + AppSpacing.vertical12`.
abstract final class AppSpacing {
  /// 4.0 — the base unit; smallest gaps (e.g. between a label and its icon).
  static const double space4 = 4;

  /// 8.0 — tight padding/gaps (e.g. chip padding, icon-to-text gaps).
  static const double space8 = 8;

  /// 12.0 — default gap between related elements within a card.
  static const double space12 = 12;

  /// 16.0 — standard screen and card padding.
  static const double space16 = 16;

  /// 20.0 — spacing between distinct sections.
  static const double space20 = 20;

  /// Horizontal-only padding, one per token — `EdgeInsets.symmetric(horizontal: spaceN)`.
  static const EdgeInsets horizontal4 = EdgeInsets.symmetric(horizontal: space4);
  static const EdgeInsets horizontal8 = EdgeInsets.symmetric(horizontal: space8);
  static const EdgeInsets horizontal12 = EdgeInsets.symmetric(horizontal: space12);
  static const EdgeInsets horizontal16 = EdgeInsets.symmetric(horizontal: space16);
  static const EdgeInsets horizontal20 = EdgeInsets.symmetric(horizontal: space20);

  /// Vertical-only padding, one per token — `EdgeInsets.symmetric(vertical: spaceN)`.
  static const EdgeInsets vertical4 = EdgeInsets.symmetric(vertical: space4);
  static const EdgeInsets vertical8 = EdgeInsets.symmetric(vertical: space8);
  static const EdgeInsets vertical12 = EdgeInsets.symmetric(vertical: space12);
  static const EdgeInsets vertical16 = EdgeInsets.symmetric(vertical: space16);
  static const EdgeInsets vertical20 = EdgeInsets.symmetric(vertical: space20);

  /// Uniform padding, one per token — `EdgeInsets.all(spaceN)`.
  static const EdgeInsets all4 = EdgeInsets.all(space4);
  static const EdgeInsets all8 = EdgeInsets.all(space8);
  static const EdgeInsets all12 = EdgeInsets.all(space12);
  static const EdgeInsets all16 = EdgeInsets.all(space16);
  static const EdgeInsets all20 = EdgeInsets.all(space20);

  /// Standard horizontal margin applied to a screen's content — confirmed
  /// on the Home screen, where every top-level content frame is inset by
  /// 16px on each side. Prefer this over `horizontal16` at screen root so
  /// the intent ("this is the page margin") reads at the call site.
  static const EdgeInsets pagePadding = horizontal16;
}
