import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';

/// The circular-cornered "next" button in the Onboarding footer
/// (Figma "Btn Nav-bar", node 521:2380) — a solid blue square with a white
/// right arrow that advances to the next slide (or finishes onboarding on
/// the last one).
class OnboardingNextButton extends StatelessWidget {
  const OnboardingNextButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  static const double _size = 46;

  /// The visible square is Figma's exact 46×46, but the *tappable* area is
  /// padded out to the 48×48 minimum touch target (WCAG/Material) — an
  /// invisible hit-area expansion, not a visual change.
  static const double _minTapTarget = 48;

  // A soft squircle, ~1/3 of the button's size — matches the design's corner.
  static final BorderRadius _radius = BorderRadius.circular(14);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: _radius,
        child: SizedBox(
          width: _minTapTarget,
          height: _minTapTarget,
          child: Center(
            child: Container(
              width: _size,
              height: _size,
              decoration: BoxDecoration(color: AppColors.primary, borderRadius: _radius),
              child: Center(
                child: AppIcon(
                  AppIcons.arrowRight,
                  size: 22,
                  color: AppColors.textInverse,
                  semanticLabel: context.l10n.t('action_next'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
