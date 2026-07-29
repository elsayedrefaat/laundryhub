import 'package:flutter/material.dart';

/// Colors specific to the auth screens (Login / Sign-Up).
///
/// These are the design's royal-blue hero/CTA tones and the neutral input
/// fills — decorative to this feature, so they live here rather than in the
/// app-wide [AppColors] palette (which is the brand's azure `#2B8CEE`).
abstract final class AuthColors {
  /// Radial-gradient stops for the hero header (light glow → deep edge).
  static const heroGlow = Color(0xFF5E92F4);
  static const heroBlue = Color(0xFF2F6BE8);
  static const heroDeep = Color(0xFF1E56D6);

  /// Translucent white for the floating bubbles.
  static const bubble = Color(0x33FFFFFF);

  /// Royal-blue primary CTA and links — matched to the hero.
  static const accent = Color(0xFF2F6BE8);

  /// Neutral input field fill and its hairline border.
  static const fieldFill = Color(0xFFF2F5F9);
  static const fieldBorder = Color(0xFFE7ECF3);
}
