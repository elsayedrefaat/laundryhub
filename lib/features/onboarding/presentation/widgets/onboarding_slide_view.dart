import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../models/onboarding_slide.dart';
import 'onboarding_illustration.dart';

/// One full-height Onboarding slide: the hero illustration above a centered
/// title and description (Figma nodes 521:2369 / 523:1933 / 523:1967).
///
/// The footer (Skip/Back, page dots, next button) is intentionally *not*
/// part of a slide — it is shared chrome owned by [OnboardingPage] so it
/// stays put while the slides swipe beneath it.
class OnboardingSlideView extends StatelessWidget {
  const OnboardingSlideView({super.key, required this.slide});

  final OnboardingSlide slide;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final l10n = context.l10n;

    return Column(
      children: [
        const Spacer(flex: 3),
        OnboardingIllustration(slide: slide),
        const SizedBox(height: AppSpacing.space20 + AppSpacing.space20),
        Padding(
          padding: AppSpacing.horizontal20,
          child: Column(
            children: [
              Text(
                l10n.t(slide.title),
                textAlign: TextAlign.center,
                style: typography.headingH5.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.space16),
              Text(
                l10n.t(slide.description),
                textAlign: TextAlign.center,
                style: typography.bodyB3Regular.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        const Spacer(flex: 2),
      ],
    );
  }
}
