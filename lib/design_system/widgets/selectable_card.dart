import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../radius/app_radius.dart';
import '../shadows/app_shadows.dart';
import '../spacing/app_spacing.dart';
import '../typography/app_typography.dart';

/// The selectable-tile pattern shared by the Create Order flow's service and
/// bag-size choices: an icon, title, and subtitle, with a highlighted
/// selected state (tinted background, primary border).
///
/// Sized entirely by its parent (no intrinsic width/height) so a grid can
/// compute a column width that actually fits the device's screen — the
/// Create Order service grid's `childAspectRatio` reproduces this card's
/// original 171×180 Figma proportions without hardcoding either value.
class SelectableCard extends StatelessWidget {
  const SelectableCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isSelected,
    required this.onTap,
  });

  final Widget icon;
  final String title;
  final String subtitle;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final decoration = BoxDecoration(
      color: isSelected ? AppColors.surfaceSelected : AppColors.surface,
      borderRadius: AppRadius.circular16,
      border: Border.all(
        color: isSelected ? AppColors.primary : AppColors.border,
        width: isSelected ? 1 : 0.2,
      ),
      boxShadow: AppShadows.card,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.circular16,
        child: Ink(
          decoration: decoration,
          child: Padding(
            padding: AppSpacing.horizontal16 + AppSpacing.vertical12,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.iconBackgroundSelected : AppColors.iconBackground,
                    borderRadius: AppRadius.circular16,
                  ),
                  child: Center(child: icon),
                ),
                const SizedBox(height: AppSpacing.space8),
                Text(
                  title,
                  style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                  textAlign: TextAlign.center,
                ),
                Text(
                  subtitle,
                  style: typography.bodyB5Medium.copyWith(color: AppColors.textSecondary),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
