import 'package:flutter/material.dart';

import '../../../../core/utils/date_labels.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/shadows/app_shadows.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';

/// One selectable day in the Schedule step's horizontal date picker.
class DateChip extends StatelessWidget {
  const DateChip({super.key, required this.date, required this.isSelected, required this.onTap});

  final DateTime date;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final color = isSelected ? AppColors.primary : AppColors.textPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.circular12,
        child: Ink(
          width: 78,
          padding: AppSpacing.all12,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.surfaceSelected : AppColors.surface,
            borderRadius: AppRadius.circular12,
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
              width: isSelected ? 1 : 0.2,
            ),
            boxShadow: AppShadows.card,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                DateLabels.month(date).toUpperCase(),
                style: typography.bodyB5Regular.copyWith(color: color),
              ),
              Text(
                date.day.toString().padLeft(2, '0'),
                style: typography.bodyB1Bold.copyWith(color: color),
              ),
              Text(
                DateLabels.weekday(date).toUpperCase(),
                style: typography.bodyB5Regular.copyWith(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
