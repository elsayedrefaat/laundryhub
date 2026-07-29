import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/shadows/app_shadows.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/saved_address.dart';

/// One row on the Saved Addresses screen: a location icon, the address's
/// label/badge/formatted line, and an edit affordance.
class AddressCard extends StatelessWidget {
  const AddressCard({super.key, required this.address, required this.onEdit});

  final SavedAddress address;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Container(
      width: double.infinity,
      padding: AppSpacing.all16,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circular16,
        border: Border.all(color: AppColors.border, width: 1),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.iconBackground,
              borderRadius: AppRadius.circular8,
            ),
            child: const Center(
              child: AppIcon(AppIcons.location, size: 20, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Text(
                      address.label,
                      style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                    ),
                    if (address.isDefault) ...[
                      const SizedBox(width: AppSpacing.space8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: const BoxDecoration(
                          color: AppColors.surfaceSelected,
                          borderRadius: AppRadius.circularFull,
                        ),
                        child: Text(
                          'DEFAULT',
                          style: typography.bodyB5Bold.copyWith(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  address.formattedAddress,
                  style: typography.bodyB4Regular.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onEdit,
            icon: AppIcon(
              AppIcons.profilePencilEdit,
              size: 20,
              color: AppColors.textBlack,
              semanticLabel: 'Edit ${address.label}',
            ),
          ),
        ],
      ),
    );
  }
}
