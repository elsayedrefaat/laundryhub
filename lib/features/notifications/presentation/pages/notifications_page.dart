import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/empty_state.dart';
import '../../../../design_system/widgets/error_state.dart';
import '../../../../design_system/widgets/loading_state.dart';
import '../../../../di/injection_container.dart' as di;
import '../../../../routing/app_routes.dart';
import '../../../orders/presentation/cubit/orders_cubit.dart';
import '../../domain/entities/app_notification.dart';
import '../cubit/notifications_cubit.dart';
import '../cubit/notifications_state.dart';

/// The Notifications screen, reached from the Home screen's bell icon.
class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: AppSpacing.pagePadding + AppSpacing.vertical8,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const AppIcon(AppIcons.backArrow, size: 20, semanticLabel: 'Back'),
                  ),
                  const SizedBox(width: AppSpacing.space4),
                  Text(
                    'Notifications',
                    style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<NotificationsCubit, NotificationsState>(
                builder: (context, state) {
                  return switch (state) {
                    NotificationsInitial() || NotificationsLoading() => const LoadingState(),
                    NotificationsError(:final message) => ErrorState(
                      message: message,
                      onRetry: () => context.read<NotificationsCubit>().load(),
                    ),
                    NotificationsLoaded(:final notifications) => RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => context.read<NotificationsCubit>().load(),
                      child: notifications.isEmpty
                          ? LayoutBuilder(
                              builder: (context, constraints) => SingleChildScrollView(
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                                  child: const Center(
                                    child: EmptyState(
                                      message: "You're all caught up — no notifications yet.",
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : ListView.separated(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding:
                                  AppSpacing.pagePadding +
                                  const EdgeInsets.only(bottom: AppSpacing.space20),
                              itemCount: notifications.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: AppSpacing.space12),
                              itemBuilder: (context, index) =>
                                  _NotificationCard(notification: notifications[index]),
                            ),
                    ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({required this.notification});

  final AppNotification notification;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final (icon, background) = switch (notification.iconType) {
      NotificationIconType.delivery => (
        const AppIcon(AppIcons.notification, size: 20, color: AppColors.primary),
        AppColors.iconBackground,
      ),
      NotificationIconType.delivered => (
        const Icon(Icons.check_circle_outline, size: 20, color: AppColors.successStrong),
        AppColors.successSubtle,
      ),
      NotificationIconType.offer => (
        const Icon(Icons.percent, size: 20, color: AppColors.warning),
        AppColors.warningSubtle,
      ),
    };

    return AppCard(
      color: notification.isUnread ? AppColors.iconBackground : null,
      borderColor: notification.isUnread ? AppColors.primary : null,
      borderWidth: notification.isUnread ? 1 : 0,
      onTap: () => _handleTap(context, notification),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: background, borderRadius: AppRadius.circular8),
            child: Center(child: icon),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  notification.title,
                  style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  notification.description,
                  style: typography.bodyB4Regular.copyWith(color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.space4),
                Text(
                  notification.timeLabel,
                  style: typography.bodyB5Regular.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          if (notification.isUnread) ...[
            const SizedBox(width: AppSpacing.space8),
            Container(
              width: 8,
              height: 8,
              margin: const EdgeInsets.only(top: 4),
              decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
            ),
          ],
        ],
      ),
    );
  }
}

/// Marks [notification] as read (if it isn't already), then navigates to
/// whatever it's linked to — currently only [NotificationTargetType.order]
/// has a real destination; promo/banner/none targets just mark as read.
Future<void> _handleTap(BuildContext context, AppNotification notification) async {
  if (notification.isUnread) {
    context.read<NotificationsCubit>().markAsRead(notification.id);
  }

  final targetId = notification.targetId;
  if (notification.targetType != NotificationTargetType.order || targetId == null) return;

  // A one-off OrdersCubit resolved straight from the DI container — this
  // fetch doesn't need to share state with the Orders tab's own cubit,
  // it just needs the same `getOrderById` capability.
  final order = await di.getIt<OrdersCubit>().getOrderById(targetId);
  if (!context.mounted) return;

  if (order == null) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(context.l10n.t('notification_order_not_found'))));
    return;
  }
  context.push(AppRoutes.orderDetail, extra: order);
}
