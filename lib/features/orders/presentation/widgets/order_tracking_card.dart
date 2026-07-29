import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/status_badge.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/tracked_order.dart';
import 'order_timeline_tile.dart';

/// The full order card shown on the Orders screen's "Active" tab: header
/// (icon, order number, title, status badge) followed by the vertical
/// timeline.
class OrderTrackingCard extends StatelessWidget {
  const OrderTrackingCard({super.key, required this.order, this.onTap});

  final TrackedOrder order;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: AppRadius.circular16,
                    ),
                    child: const Center(
                      child: AppIcon(AppIcons.ordersTruck, width: 22, height: 16),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Order #${order.orderNumber}',
                        style: typography.bodyB5Medium.copyWith(color: AppColors.textSecondary),
                      ),
                      Text(
                        // Figma sets this in Manrope, not Nunito — see
                        // docs/design-system/icons.md's font-family note.
                        order.title,
                        style: typography.bodyB2Regular.copyWith(color: AppColors.textPrimary),
                      ),
                    ],
                  ),
                ],
              ),
              StatusBadge(
                label: order.statusLabel,
                tone: order.status == OrderStatus.cancelled
                    ? AppStatusTone.error
                    : AppStatusTone.success,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space16),
          for (var i = 0; i < order.timeline.length; i++)
            OrderTimelineTile(
              step: order.timeline[i],
              isFirst: i == 0,
              isLast: i == order.timeline.length - 1,
            ),
        ],
      ),
    );
  }
}
