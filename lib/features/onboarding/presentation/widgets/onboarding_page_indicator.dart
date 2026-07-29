import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';

/// The row of page dots on the Onboarding screens (Figma node 521:2376).
///
/// The active page is a wide blue pill; the others are short light-blue
/// dots. Widths animate as the page changes so swiping reads continuously.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({super.key, required this.count, required this.currentIndex});

  final int count;
  final int currentIndex;

  // Figma dot metrics: 9px tall, 34px wide when active / 10px when not,
  // separated by a 6px gap.
  static const double _height = 9;
  static const double _activeWidth = 34;
  static const double _dotWidth = 10;
  static const double _gap = 6;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
            margin: EdgeInsets.only(right: i == count - 1 ? 0 : _gap),
            width: i == currentIndex ? _activeWidth : _dotWidth,
            height: _height,
            decoration: BoxDecoration(
              color: i == currentIndex ? AppColors.primaryVivid : AppColors.primaryLight,
              borderRadius: AppRadius.circularFull,
            ),
          ),
      ],
    );
  }
}
