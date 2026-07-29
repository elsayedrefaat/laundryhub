import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../domain/entities/pickup_location.dart';

/// The Home screen's pickup-location selector card.
class PickupLocationCard extends StatelessWidget {
  const PickupLocationCard({super.key, required this.location, required this.onTap});

  final PickupLocation location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return AppCard(
      onTap: onTap,
      padding: AppSpacing.horizontal12 + AppSpacing.vertical16,
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.iconBackground,
              borderRadius: AppRadius.circular8,
            ),
            child: const Center(
              child: AppIcon(AppIcons.location, size: 20, color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.space8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Choose your pickup location and get started',
                  style: typography.bodyB4Medium.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.space4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      location.label,
                      style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                    ),
                    const SizedBox(width: AppSpacing.space4),
                    const AppIcon(AppIcons.chevronDown, size: 20, color: AppColors.textPrimary),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
