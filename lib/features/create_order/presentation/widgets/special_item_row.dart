import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/shadows/app_shadows.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/quantity_stepper.dart';
import '../../domain/entities/special_item.dart';

/// One optional special item row (e.g. "Blanket — $8") with a quantity
/// stepper, on the "Bag & Items" step.
class SpecialItemRow extends StatelessWidget {
  const SpecialItemRow({super.key, required this.item, required this.onQuantityChanged});

  final SpecialItem item;
  final ValueChanged<int> onQuantityChanged;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Container(
      padding: AppSpacing.horizontal16 + AppSpacing.vertical12,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circular16,
        border: Border.all(color: AppColors.border, width: 0.2),
        boxShadow: AppShadows.decorative,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.name,
                  style: typography.bodyB4Bold.copyWith(color: AppColors.textPrimary),
                ),
                Text(
                  '\$${item.price.toStringAsFixed(0)}',
                  style: typography.bodyB3Bold.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          QuantityStepper(quantity: item.quantity, onChanged: onQuantityChanged),
        ],
      ),
    );
  }
}
