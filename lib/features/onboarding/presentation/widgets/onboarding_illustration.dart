import 'package:flutter/material.dart';

import '../models/onboarding_slide.dart';

/// The hero illustration of an Onboarding slide: a blue gradient "card" with
/// the slide's 3D character composited on top, overflowing the card's edges
/// exactly as in the Figma design (nodes `523:1921`/`1931` and siblings).
///
/// The card is drawn in Flutter (rather than baked into the image) so it
/// stays pixel-identical across all three slides and crisp at any density.
/// The character is the full-resolution transparent PNG, placed in a rounded
/// window laid over the card — scaled and offset within that window so the
/// window crops it just as the design does.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({super.key, required this.slide});

  final OnboardingSlide slide;

  // Blue card, Figma node 523:1921: a top-to-bottom gradient, 210×326 with a
  // 30px corner radius. These stops are raw design fills (not palette
  // tokens), so they live here with the one widget that draws the card.
  static const Color _cardTop = Color(0xFF2A7FF4);
  static const Color _cardBottom = Color(0xFFC1DAF9);
  static const double _cardDesignWidth = 210;
  static const double _cardDesignRadius = 30;
  static const double _windowDesignRadius = 14.804;
  static const double _cardAspectRatio = 210 / 326; // width / height

  /// The card takes this share of the available width (≈ the design's
  /// 210/390). Kept below `1 / maxWindowWidthFactor` (≈0.77) so the widest
  /// character still fits within the slide once it overflows the card.
  static const double _cardWidthFraction = 0.54;

  /// Upper bound on the card width so the illustration never grows huge on
  /// wide phones or tablets (and never blows past the vertical budget).
  static const double _maxCardWidth = 232;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth * _cardWidthFraction).clamp(0.0, _maxCardWidth);
        final cardHeight = cardWidth / _cardAspectRatio;
        final scale = cardWidth / _cardDesignWidth;

        final windowWidth = cardWidth * slide.windowWidthFactor;
        final windowHeight = cardHeight * slide.windowHeightFactor;
        final imageHeight = windowHeight * slide.imageHeightFactor;

        return SizedBox(
          width: cardWidth,
          height: cardHeight,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // The gradient card fills the sized box.
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(_cardDesignRadius * scale),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [_cardTop, _cardBottom],
                    ),
                  ),
                ),
              ),
              // The character window: centered horizontally, top-anchored to
              // the card, clipping the character to a rounded rectangle.
              Positioned(
                top: cardHeight * slide.windowTopFactor,
                left: (cardWidth - windowWidth) / 2,
                width: windowWidth,
                height: windowHeight,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(_windowDesignRadius * scale),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        top: windowHeight * slide.imageTopFactor,
                        left: 0,
                        width: windowWidth,
                        height: imageHeight,
                        child: Image.asset(
                          slide.illustrationAsset,
                          fit: BoxFit.fill,
                          // Decode near the on-screen pixel width rather than
                          // the full ~1080px source, so memory tracks display.
                          cacheWidth: (windowWidth * MediaQuery.devicePixelRatioOf(context))
                              .round(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
