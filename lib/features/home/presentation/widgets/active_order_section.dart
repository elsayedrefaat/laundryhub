import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/empty_state.dart';
import '../../../../design_system/widgets/order_progress_bar.dart';
import '../../../../design_system/widgets/status_badge.dart';
import '../../domain/entities/active_order.dart';

/// The Home screen's "Active Order" section — the in-progress order card,
/// or an empty state when there is none.
class ActiveOrderSection extends StatelessWidget {
  const ActiveOrderSection({super.key, required this.order, required this.onTap});

  final ActiveOrder? order;

  /// Tapping the card navigates to it — there's no separate "Track Order"
  /// link anymore (removed: redundant now that the whole card is tappable).
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final order = this.order;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text('Active Order', style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary)),
        const SizedBox(height: AppSpacing.space12),
        if (order == null)
          const EmptyState(message: 'No active order yet — schedule a pickup to get started.')
        else
          AppCard(
            onTap: onTap,
            padding: AppSpacing.horizontal12 + AppSpacing.vertical16,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(
                    color: AppColors.iconBackground,
                    borderRadius: AppRadius.circular16,
                  ),
                  child: const Center(child: AppIcon(AppIcons.laundryMachine, size: 30)),
                ),
                const SizedBox(width: AppSpacing.space8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'Order #${order.orderNumber}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: typography.bodyB5Medium.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.space4),
                                Text(
                                  order.pickupTimeLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: typography.bodyB3Bold.copyWith(
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.space8),
                          StatusBadge(label: order.status.label, tone: AppStatusTone.success),
                        ],
                      ),
                      // Figma's literal 10px gap here — off the 4pt scale,
                      // so not built from an AppSpacing token.
                      const SizedBox(height: 10),
                      OrderProgressBar(progress: order.progress),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
