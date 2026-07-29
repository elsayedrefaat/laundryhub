import 'package:flutter/foundation.dart';

/// The content and illustration layout of a single Onboarding slide.
///
/// Onboarding is a purely presentational feature (static, bundled content
/// with no data source), so — like the Splash screen — it has no domain or
/// data layer; this immutable view model lives directly under
/// `presentation/` and is the single source of truth for the three slides.
///
/// Each slide's illustration is a transparent character cut-out (exported
/// from Figma at full resolution) composited over a shared blue gradient
/// card by [OnboardingIllustration]. In Figma the character sits in a
/// rounded "window" laid over the card, and the image is scaled/offset
/// inside that window — the `*Factor` fields below reproduce that placement
/// exactly. They are expressed as fractions (of the card's or window's size)
/// so the composition scales with the card at any screen width.
@immutable
class OnboardingSlide {
  const OnboardingSlide({
    required this.title,
    required this.description,
    required this.illustrationAsset,
    required this.windowWidthFactor,
    required this.windowHeightFactor,
    required this.windowTopFactor,
    required this.imageTopFactor,
    required this.imageHeightFactor,
  });

  /// `AppLocalizations` key for the headline, e.g. `'onboarding_slide1_title'`
  /// — resolved at render time (in [OnboardingSlideView]) rather than stored
  /// as literal text, so this stays a `const` list while still localizing.
  final String title;

  /// `AppLocalizations` key for the line beneath [title].
  final String description;

  /// Transparent character PNG under `assets/images/onboarding/`.
  final String illustrationAsset;

  /// Character window width / description card width. Above 1.0 — the window
  /// is wider than the card, so the character overflows its sides.
  final double windowWidthFactor;

  /// Character window height / card height.
  final double windowHeightFactor;

  /// Window top edge offset from the card's top, as a fraction of card
  /// height (negative rises above the card).
  final double windowTopFactor;

  /// The image's top offset within its (clipping) window, as a fraction of
  /// the window height — negative, so the image is pushed up and its top is
  /// cropped by the window.
  final double imageTopFactor;

  /// The image's rendered height as a fraction of the window height (≥ 1.0
  /// when the image is taller than the window it is cropped into).
  final double imageHeightFactor;
}
