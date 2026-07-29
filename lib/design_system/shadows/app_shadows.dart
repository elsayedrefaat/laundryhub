import 'package:flutter/material.dart';

/// Shadow tokens extracted from the Laundry App Figma file's production
/// screens (Home, Create Order). Figma defines exactly two named shadow
/// effects; both are exposed here as semantic tokens.
///
/// Dark theme: deferred to `AppTheme` (a later iteration), which is the
/// right seam for this decision — drop shadows read poorly on dark
/// surfaces, and Material 3's own dark theme guidance favors a surface-tint
/// elevation overlay over a literal shadow. Whether that means dimming
/// these values, swapping them for an overlay, or omitting them entirely
/// is a decision `AppTheme` makes per `Brightness`, not something this
/// token file should pre-empt today with no real dark spec to match yet.
abstract final class AppShadows {
  /// Figma: `Cards Shadow` (`#00000014`, blur 20). For selectable /
  /// interactive card surfaces — service cards, bag-size cards, and the
  /// special-item rows they contain.
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 20 / 255), // Figma: #00000014
      blurRadius: 20,
    ),
  ];

  /// Figma: `Non Clickable` (`#0000000F`, blur 10). For decorative,
  /// non-interactive surfaces — e.g. the Home screen's promo banner.
  static const List<BoxShadow> decorative = [
    BoxShadow(
      color: Color.fromRGBO(0, 0, 0, 15 / 255), // Figma: #0000000F
      blurRadius: 10,
    ),
  ];
}
