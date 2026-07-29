import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/shadows/app_shadows.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';

/// The Profile screen's 3-up stat row: order count, membership tier, and
/// next pickup, separated by vertical dividers.
class ProfileStatsCard extends StatelessWidget {
  const ProfileStatsCard({
    super.key,
    required this.ordersCount,
    required this.membershipTier,
    required this.nextPickupLabel,
  });

  final int ordersCount;
  final String membershipTier;
  final String nextPickupLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:
          AppSpacing.horizontal20 +
          AppSpacing.vertical12 +
          const EdgeInsets.only(top: 2, bottom: 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circular16,
        border: Border.all(color: AppColors.border, width: 0.2),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Expanded(
            child: _Stat(
              icon: AppIcons.profileFile,
              iconColor: AppColors.success,
              value: '$ordersCount',
              label: 'Orders',
            ),
          ),
          const _StatDivider(),
          Expanded(
            child: _Stat(
              icon: AppIcons.profileGoldMedal,
              iconColor: AppColors.warning,
              value: membershipTier,
              label: 'Member',
            ),
          ),
          const _StatDivider(),
          Expanded(
            child: _Stat(
              icon: AppIcons.profileCalendar,
              iconColor: AppColors.error,
              value: nextPickupLabel,
              label: 'Next pickup',
            ),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider();

  @override
  Widget build(BuildContext context) =>
      Container(width: 1, height: 28, color: AppColors.divider.withValues(alpha: 0.7));
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final String icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(icon, size: 20, color: iconColor),
            const SizedBox(width: AppSpacing.space4 + 6),
            Text(value, style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary)),
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: typography.bodyB5Medium.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}
