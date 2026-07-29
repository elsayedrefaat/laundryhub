import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import 'onboarding_next_button.dart';
import 'onboarding_page_indicator.dart';

/// The persistent Onboarding footer (Figma node 521:2374): a leading text
/// action on the left, the page dots centered, and the next button on the
/// right.
///
/// A [Stack] keeps the dots optically centred regardless of the leading
/// label's width ("Skip" vs "Back"), matching the design where the dots sit
/// at a fixed centre.
class OnboardingFooter extends StatelessWidget {
  const OnboardingFooter({
    super.key,
    required this.count,
    required this.currentIndex,
    required this.leadingLabel,
    required this.onLeadingPressed,
    required this.onNextPressed,
  });

  final int count;
  final int currentIndex;

  /// "Skip" on the first slides, "Back" on the last.
  final String leadingLabel;
  final VoidCallback onLeadingPressed;
  final VoidCallback onNextPressed;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return SizedBox(
      height: 46,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onLeadingPressed,
              style: TextButton.styleFrom(
                padding: AppSpacing.vertical8,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                leadingLabel,
                style: typography.bodyB3Bold.copyWith(color: AppColors.textSecondary),
              ),
            ),
          ),
          OnboardingPageIndicator(count: count, currentIndex: currentIndex),
          Align(
            alignment: Alignment.centerRight,
            child: OnboardingNextButton(onPressed: onNextPressed),
          ),
        ],
      ),
    );
  }
}
