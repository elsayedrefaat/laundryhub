import 'package:flutter/material.dart';

/// Corner-radius tokens extracted from the Laundry App Figma file's
/// production screens (Home, Orders, Create Order, Profile).
///
/// Named after their literal value (e.g. [radius16] is `16.0`), for the
/// same reason as `AppSpacing`'s constants — Figma's own token names
/// (`CornerRadias 2`, `CornerRadias 3`, ...) are sequential indices, not
/// the pixel values themselves, so mirroring them verbatim would just move
/// the ambiguity into this file instead of removing it.
///
/// Every raw value has a matching [BorderRadius] built from it
/// ([circular16], etc.) — use those directly on `BoxDecoration.borderRadius`,
/// `ClipRRect.borderRadius`, and similar, instead of writing
/// `BorderRadius.circular(...)` at the call site.
abstract final class AppRadius {
  /// 8.0 — small controls (e.g. buttons).
  static const double radius8 = 8;

  /// 12.0 — chips and time-slot selectors.
  static const double radius12 = 12;

  /// 16.0 — the default card radius (service cards, bag cards, icon chips).
  static const double radius16 = 16;

  /// 20.0 — larger cards seen on the Bag & Items step.
  static const double radius20 = 20;

  /// 24.0 — the largest bespoke radius seen (Orders screen cards).
  static const double radius24 = 24;

  /// 999.0 — "fully rounded": pills, the bottom nav item, and the
  /// quantity-stepper's circular buttons. Not a literal pixel radius —
  /// it's the standard CSS/Figma trick of using a value larger than half
  /// the element's height so the corners always resolve to a full stadium
  /// or circle, regardless of the element's actual size.
  static const double radiusFull = 999;

  static const BorderRadius circular8 = BorderRadius.all(Radius.circular(radius8));
  static const BorderRadius circular12 = BorderRadius.all(Radius.circular(radius12));
  static const BorderRadius circular16 = BorderRadius.all(Radius.circular(radius16));
  static const BorderRadius circular20 = BorderRadius.all(Radius.circular(radius20));
  static const BorderRadius circular24 = BorderRadius.all(Radius.circular(radius24));
  static const BorderRadius circularFull = BorderRadius.all(Radius.circular(radiusFull));
}
