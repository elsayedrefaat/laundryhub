import 'package:flutter/material.dart';

/// Color tokens extracted from the Laundry App Figma file's production
/// screens (Home, Orders, Create Order, Profile). The Component Preview
/// page's orange token set is not used — it is unused boilerplate.
abstract final class AppColors {
  // Brand
  static const Color primary = Color(0xFF2B8CEE);
  static const Color primaryLight = Color(0xFFBBCCFF);
  static const Color link = Color(0xFF2563EB);

  /// Figma `Primary/400` (#4877FF) — a more saturated brand blue than
  /// [primary]. Used for the active page-indicator dot on the Onboarding
  /// screens (inactive dots use [primaryLight], Figma `Primary/200`).
  static const Color primaryVivid = Color(0xFF4877FF);

  /// The two stops of the brand's blue decorative gradient — used by both
  /// the Home promo banner and the splash screen (same two Figma colors,
  /// different angle/stop positions per screen).
  static const Color gradientBlueStart = Color(0xFF4C9BFF);
  static const Color gradientBlueEnd = Color(0xFF0969C9);

  // Text
  static const Color textPrimary = Color(0xFF13182F);
  static const Color textSecondary = Color(0xFF6F6F6F);
  static const Color textInverse = Color(0xFFFFFFFF);
  static const Color textDark = Color(0xFF28303F);
  static const Color textBlack = Color(0xFF2F2F2F);
  static const Color labelPrimary = Color(0xFF000000);

  // Icons
  static const Color iconDefault = Color(0xFF161616);
  static const Color iconBackground = Color(0xFFE9EFFF);
  static const Color iconBackgroundSelected = surface;

  // Surfaces / backgrounds
  static const Color background = Color(0xFFF8FAFC);
  static const Color surface = Color(0xFFFEFEFE);
  static const Color surfaceSelected = Color(0xFFE9EFFF);
  static const Color surfaceTint = Color(0xFFF4F7FF);
  static const Color tap = Color(0xFFF2F5F9);
  static const Color toggleMinus = Color(0xFFDDDDDD);

  // Borders / dividers
  static const Color border = Color(0xFF6F6F6F);
  static const Color divider = Color(0xFFC5C5C5);
  static const Color borderSubtle = Color(0xFFF1F5F9);
  static const Color disabledTrack = Color(0xFFE2E8F0);

  // Status
  static const Color success = Color(0xFF43B75C);
  static const Color successStrong = Color(0xFF37954B);
  static const Color successSubtle = Color(0xFFECF8EF);
  static const Color warning = Color(0xFFFFAA00);

  /// Pale amber tint, same "subtle background for a saturated status color"
  /// pattern as [successSubtle]/[errorSubtle] — used behind a warning icon
  /// (the Notifications "offer" icon, the Add Address map-verification
  /// banner). Previously redefined inline in both places; promoted here so
  /// there's one source of truth.
  static const Color warningSubtle = Color(0xFFFEF6E0);
  static const Color error = Color(0xFFEE453F);

  /// Pale red tint, same "subtle background for a saturated status color"
  /// pattern as [successSubtle] — used behind the Connection Error state's
  /// icon circle and the Orders History "Cancelled" pill.
  static const Color errorSubtle = Color(0xFFFDECEC);
}
