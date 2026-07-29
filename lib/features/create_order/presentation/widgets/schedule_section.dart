import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/schedule_slot.dart';
import 'date_chip.dart';
import 'time_slot_chip.dart';

/// One "choose a date + time" section, reused for both Pickup and Delivery
/// on the Schedule step.
class ScheduleSection extends StatelessWidget {
  const ScheduleSection({
    super.key,
    required this.title,
    required this.subtitle,
    required this.dates,
    required this.selectedSlot,
    required this.onSlotSelected,
  });

  final String title;
  final String subtitle;
  final List<DateTime> dates;
  final ScheduleSlot? selectedSlot;
  final ValueChanged<ScheduleSlot> onSlotSelected;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final selectedDate = selectedSlot?.date ?? dates.first;
    final selectedPeriod = selectedSlot?.period ?? SlotPeriod.morning;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(title, style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary)),
        Text(subtitle, style: typography.bodyB3Regular.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: AppSpacing.space12),
        SizedBox(
          height: 90,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: dates.length,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.space16),
            itemBuilder: (context, index) {
              final date = dates[index];
              return DateChip(
                date: date,
                isSelected: _isSameDay(date, selectedDate),
                onTap: () => onSlotSelected(ScheduleSlot(date: date, period: selectedPeriod)),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.space12),
        Row(
          children: [
            TimeSlotChip(
              period: SlotPeriod.morning,
              isSelected: selectedPeriod == SlotPeriod.morning,
              onTap: () =>
                  onSlotSelected(ScheduleSlot(date: selectedDate, period: SlotPeriod.morning)),
            ),
            const SizedBox(width: AppSpacing.space16),
            TimeSlotChip(
              period: SlotPeriod.afternoon,
              isSelected: selectedPeriod == SlotPeriod.afternoon,
              onTap: () =>
                  onSlotSelected(ScheduleSlot(date: selectedDate, period: SlotPeriod.afternoon)),
            ),
          ],
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
