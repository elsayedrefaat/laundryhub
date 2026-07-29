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

/// A compact past-order summary row shown on the Orders screen's "History"
/// tab — order number, date/service/total, and a status pill. Unlike
/// [OrderTrackingCard] (the Active tab's full timeline card), a past order
/// doesn't need its whole timeline re-shown in the list; tapping the row
/// opens the full [OrderDetailPage] instead.
class OrderHistoryRow extends StatelessWidget {
  const OrderHistoryRow({super.key, required this.order, required this.onTap});

  final TrackedOrder order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final isCancelled = order.status == OrderStatus.cancelled;

    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.iconBackground,
              borderRadius: AppRadius.circular16,
            ),
            child: const Center(child: AppIcon(AppIcons.ordersTruck, width: 22, height: 16)),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Order #${order.orderNumber}',
                  style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                ),
                Text(
                  '${order.historyDateLabel} · ${order.serviceSummaryLabel} · \$${order.total.toStringAsFixed(2)}',
                  style: typography.bodyB5Regular.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.space8),
          StatusBadge(
            label: isCancelled ? 'Cancelled' : 'Delivered',
            tone: isCancelled ? AppStatusTone.error : AppStatusTone.success,
          ),
        ],
      ),
    );
  }
}
