import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/order_timeline_step.dart';

/// One row of a [TrackedOrder]'s vertical timeline, including the
/// connecting line segments above/below its marker.
///
/// Figma renders the connecting line as a single continuous element behind
/// all steps; this composes the same visual from per-row line segments
/// instead, which is simpler and produces an identical result.
class OrderTimelineTile extends StatelessWidget {
  const OrderTimelineTile({
    super.key,
    required this.step,
    required this.isFirst,
    required this.isLast,
  });

  final OrderTimelineStep step;
  final bool isFirst;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final isCompleted = step.status == TimelineStepStatus.completed;
    final isCurrent = step.status == TimelineStepStatus.current;
    final isUpcoming = step.status == TimelineStepStatus.upcoming;

    final marker = Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isUpcoming ? AppColors.disabledTrack : AppColors.primary,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.textInverse, width: 4),
      ),
      child: switch ((isCompleted, isCurrent)) {
        (true, _) => const Center(
          child: AppIcon(AppIcons.ordersTimelineCheck, width: 9, height: 7),
        ),
        (_, true) => Center(
          child: Container(
            width: 8,
            height: 8,
            decoration: const BoxDecoration(color: AppColors.textInverse, shape: BoxShape.circle),
          ),
        ),
        _ => null,
      },
    );

    final content = Opacity(
      opacity: isUpcoming ? 0.4 : 1,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            step.title,
            style: typography.bodyB3Regular.copyWith(
              color: isCurrent ? AppColors.primary : AppColors.textPrimary,
            ),
          ),
          Text(
            step.timestampLabel,
            style: typography.bodyB5Regular.copyWith(color: AppColors.textSecondary),
          ),
          if (isCurrent) ...[
            const SizedBox(height: AppSpacing.space8),
            const _LiveTrackingPreview(),
          ],
        ],
      ),
    );

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 24,
            child: Column(
              children: [
                if (!isFirst)
                  Container(width: 2, height: AppSpacing.space8, color: AppColors.borderSubtle),
                marker,
                if (!isLast) Expanded(child: Container(width: 2, color: AppColors.borderSubtle)),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space8),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.space16),
              child: content,
            ),
          ),
        ],
      ),
    );
  }
}

/// The "Picked Up" step's live-tracking preview. See
/// `docs/design-system/icons.md` for why this is a static placeholder image.
class _LiveTrackingPreview extends StatelessWidget {
  const _LiveTrackingPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.1)),
        borderRadius: AppRadius.circular24,
      ),
      child: ClipRRect(
        borderRadius: AppRadius.circular24,
        child: SizedBox(
          height: 128,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(AppIcons.ordersLiveTrackingPlaceholder, fit: BoxFit.cover),
              Container(color: AppColors.primary.withValues(alpha: 0.2)),
              Center(
                child: Container(
                  padding: AppSpacing.horizontal12 + AppSpacing.vertical4,
                  decoration: BoxDecoration(
                    color: AppColors.textInverse.withValues(alpha: 0.9),
                    borderRadius: AppRadius.circularFull,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppIcon(AppIcons.ordersTrackingPin, size: 13),
                      const SizedBox(width: AppSpacing.space4),
                      Text(
                        'LIVE TRACKING',
                        style: AppTypography.of(
                          context,
                        ).bodyB5Regular.copyWith(color: AppColors.textPrimary, letterSpacing: 0.5),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
