import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/empty_state.dart';
import '../../../../design_system/widgets/error_state.dart';
import '../../../../design_system/widgets/loading_state.dart';
import '../../../../routing/app_routes.dart';
import '../../domain/entities/tracked_order.dart';
import '../cubit/orders_cubit.dart';
import '../cubit/orders_state.dart';
import '../widgets/order_history_row.dart';
import '../widgets/order_tracking_card.dart';
import '../widgets/orders_tab_switcher.dart';

/// The Orders screen — Active/History tabs over the order-tracking timeline.
class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  OrdersTab _tab = OrdersTab.active;

  @override
  void initState() {
    super.initState();
    context.read<OrdersCubit>().load();
  }

  /// Pushes the order-detail screen, then reloads — the detail screen owns
  /// a separate [OrdersCubit] instance (see `app_router.dart`), so a rating
  /// submitted there doesn't reach this screen's own cubit instance on its
  /// own. Reloading on return is simpler and more robust than trying to
  /// keep the two instances in sync.
  Future<void> _openDetail(TrackedOrder order) async {
    await context.push(AppRoutes.orderDetail, extra: order);
    if (mounted) context.read<OrdersCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.space16,
            right: AppSpacing.space16,
            top: AppSpacing.space16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Orders',
                style: AppTypography.of(context).headingH5.copyWith(color: AppColors.textPrimary),
              ),
              const SizedBox(height: AppSpacing.space16),
              OrdersTabSwitcher(selected: _tab, onChanged: (tab) => setState(() => _tab = tab)),
              const SizedBox(height: AppSpacing.space12),
              Expanded(
                child: BlocBuilder<OrdersCubit, OrdersState>(
                  builder: (context, state) {
                    return switch (state) {
                      OrdersInitial() || OrdersLoading() => const LoadingState(),
                      OrdersError(:final message) => ErrorState(
                        message: message,
                        onRetry: () => context.read<OrdersCubit>().load(),
                      ),
                      OrdersLoaded(:final data) => RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: () => context.read<OrdersCubit>().load(),
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.only(bottom: 120),
                          child: _tab == OrdersTab.active
                              ? (data.activeOrder != null
                                    ? OrderTrackingCard(
                                        order: data.activeOrder!,
                                        onTap: () => _openDetail(data.activeOrder!),
                                      )
                                    : const EmptyState(message: 'No active order right now.'))
                              : (data.historyOrders.isEmpty
                                    ? const EmptyState(
                                        message: 'Your order history will show up here.',
                                      )
                                    : Column(
                                        children: [
                                          for (final order in data.historyOrders)
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                bottom: AppSpacing.space12,
                                              ),
                                              child: OrderHistoryRow(
                                                order: order,
                                                onTap: () => _openDetail(order),
                                              ),
                                            ),
                                        ],
                                      )),
                        ),
                      ),
                    };
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
