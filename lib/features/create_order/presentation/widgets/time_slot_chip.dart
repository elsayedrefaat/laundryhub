import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/schedule_slot.dart';

/// One selectable time-of-day slot (Morning/Afternoon) in the Schedule step.
class TimeSlotChip extends StatelessWidget {
  const TimeSlotChip({
    super.key,
    required this.period,
    required this.isSelected,
    required this.onTap,
  });

  final SlotPeriod period;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final label = period == SlotPeriod.morning ? 'MORNING' : 'AFTERNOON';
    final time = period == SlotPeriod.morning ? '09:00 AM' : '02:00 PM';
    final color = isSelected ? AppColors.primary : AppColors.textPrimary;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadius.circular12,
          child: Ink(
            padding: AppSpacing.horizontal12 + AppSpacing.vertical8,
            decoration: BoxDecoration(
              color: isSelected ? AppColors.surfaceSelected : AppColors.surface,
              borderRadius: AppRadius.circular12,
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
                width: isSelected ? 1 : 0.2,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: typography.bodyB5Regular.copyWith(color: AppColors.textSecondary),
                    ),
                    Text(time, style: typography.bodyB2Bold.copyWith(color: color)),
                  ],
                ),
                Icon(
                  isSelected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                  color: isSelected ? AppColors.primary : AppColors.border,
                  size: 24,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
