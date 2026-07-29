import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/shadows/app_shadows.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/bag_option.dart';

/// A selectable bag-size row on the "Bag & Items" step, with an optional
/// "MOST POPULAR" ribbon (shown on the medium bag in Figma).
class BagOptionTile extends StatelessWidget {
  const BagOptionTile({
    super.key,
    required this.bag,
    required this.isSelected,
    required this.onTap,
  });

  final BagOption bag;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Padding(
      padding: bag.isMostPopular ? const EdgeInsets.only(top: 9) : EdgeInsets.zero,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: Colors.transparent,
            child: Ink(
              width: double.infinity,
              decoration: BoxDecoration(
                color: isSelected ? AppColors.surfaceSelected : AppColors.surface,
                borderRadius: AppRadius.circular16,
                border: Border.all(
                  color: isSelected ? AppColors.primary : AppColors.border,
                  width: isSelected ? 1 : 0.2,
                ),
                boxShadow: AppShadows.card,
              ),
              child: InkWell(
                onTap: onTap,
                borderRadius: AppRadius.circular16,
                child: Padding(
                  padding: AppSpacing.all16,
                  child: Row(
                    children: [
                      Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.iconBackgroundSelected
                              : AppColors.iconBackground,
                          borderRadius: AppRadius.circular16,
                        ),
                        child: const Center(child: AppIcon(AppIcons.laundryBag, size: 40)),
                      ),
                      const SizedBox(width: AppSpacing.space12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              bag.title,
                              style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                            ),
                            Text(
                              bag.subtitle,
                              style: typography.bodyB5Medium.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '\$${bag.price.toStringAsFixed(0)}',
                        style: typography.bodyB1Bold.copyWith(color: AppColors.primary),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (bag.isMostPopular)
            Positioned(
              top: -9,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: AppSpacing.horizontal8 + AppSpacing.vertical4,
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: AppRadius.circular20,
                  ),
                  child: Text(
                    'MOST POPULAR',
                    style: typography.bodyB5Bold.copyWith(color: AppColors.textInverse),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
