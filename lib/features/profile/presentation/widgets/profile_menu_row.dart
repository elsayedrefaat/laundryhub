import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';

/// One row inside a Profile section card (Account/Activity/Preferences) —
/// an icon box, a title/subtitle pair, and a trailing widget (a chevron by
/// default, or a caller-supplied badge/pill/switch).
class ProfileMenuRow extends StatelessWidget {
  const ProfileMenuRow({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final String icon;
  final String title;
  final String? subtitle;

  /// Defaults to a chevron-right if left `null`.
  final Widget? trailing;

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: AppSpacing.horizontal16 + AppSpacing.vertical8,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: AppRadius.circular8,
                border: Border.all(color: AppColors.toggleMinus, width: 0.5),
              ),
              child: Center(child: AppIcon(icon, size: 20, color: AppColors.textBlack)),
            ),
            const SizedBox(width: AppSpacing.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: typography.bodyB3Medium.copyWith(color: AppColors.textPrimary),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: typography.bodyB5Regular.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                const AppIcon(AppIcons.profileChevronRight, size: 20, color: AppColors.textBlack),
          ],
        ),
      ),
    );
  }
}
