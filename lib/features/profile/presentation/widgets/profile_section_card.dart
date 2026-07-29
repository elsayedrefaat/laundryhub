import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/shadows/app_shadows.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';

/// A titled card wrapping a set of [ProfileMenuRow]s, with a divider
/// between each row — reused for the Account, Activity, and Preferences
/// sections.
class ProfileSectionCard extends StatelessWidget {
  const ProfileSectionCard({super.key, required this.title, required this.rows});

  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(bottom: AppSpacing.space8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circular16,
        border: Border.all(color: AppColors.border, width: 0.4),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.space16,
              AppSpacing.space16,
              AppSpacing.space16,
              AppSpacing.space8,
            ),
            child: Text(
              title,
              style: typography.bodyB3SemiBold.copyWith(color: AppColors.textPrimary),
            ),
          ),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const Divider(height: 1, color: AppColors.divider),
            rows[i],
          ],
        ],
      ),
    );
  }
}
