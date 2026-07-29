import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_button.dart';

/// The Home screen's promotional banner.
///
/// Figma specifies the background as a 124.55° linear gradient; approximated
/// here with a top-left-to-bottom-right gradient rather than the exact
/// angle, since Flutter's [Alignment]-based gradients don't map 1:1 to
/// Figma's angle notation and the visual difference is negligible for a
/// decorative background.
class PromoBanner extends StatelessWidget {
  const PromoBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onClaimTap,
  });

  final String title;

  /// `null` when the active banner row has no subtitle set — the layout
  /// simply omits that line rather than showing an empty gap.
  final String? subtitle;

  final VoidCallback onClaimTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return ClipRRect(
      borderRadius: AppRadius.circular16,
      child: Stack(
        children: [
          Container(
            width: double.infinity,
            padding: AppSpacing.all16,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.gradientBlueStart, AppColors.gradientBlueEnd],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: typography.bodyB1Bold.copyWith(color: AppColors.textInverse)),
                if (subtitle != null) ...[
                  const SizedBox(height: AppSpacing.space4),
                  Text(
                    subtitle!,
                    style: typography.bodyB3Regular.copyWith(color: AppColors.textInverse),
                  ),
                ],
                const SizedBox(height: AppSpacing.space12),
                AppButton(
                  label: 'Claim Now',
                  variant: AppButtonVariant.tinted,
                  // No rocket icon exists in the Figma file (unresolved
                  // source layer, no vector to export) — see
                  // docs/design-system/icons.md for the fallback rationale.
                  icon: const Icon(
                    Icons.rocket_launch_outlined,
                    size: 20,
                    color: AppColors.primary,
                  ),
                  onPressed: onClaimTap,
                ),
              ],
            ),
          ),
          const Positioned(
            // Figma places this at left:234.63/top:30.21 within a 358-wide
            // container — reads as right:-3/top:30 from the trailing edge,
            // bleeding slightly past the card's rounded corner (clipped by
            // the ClipRRect above) rather than sitting well inside it.
            right: -3,
            top: 30,
            child: IgnorePointer(child: AppIcon(AppIcons.promoGift, width: 120, height: 106)),
          ),
        ],
      ),
    );
  }
}
