import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/error_state.dart';
import '../../../../design_system/widgets/loading_state.dart';
import '../../../../routing/app_routes.dart';
import '../../../../routing/create_order_prefill.dart';
import '../../domain/entities/home_data.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/active_order_section.dart';
import '../widgets/home_header.dart';
import '../widgets/pickup_location_card.dart';
import '../widgets/pickup_location_sheet.dart';
import '../widgets/promo_banner.dart';
import '../widgets/quick_reorder_section.dart';

/// The Home screen — the app's landing destination after launch.
///
/// Assumes a [HomeCubit] is already provided above it in the widget tree
/// (see `lib/di/`), and triggers the initial load itself.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    context.read<HomeCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            return switch (state) {
              HomeInitial() || HomeLoading() => const LoadingState(),
              HomeError(:final message) => ErrorState(
                message: message,
                onRetry: () => context.read<HomeCubit>().load(),
              ),
              HomeLoaded(:final data) => _HomeContent(data: data),
            };
          },
        ),
      ),
    );
  }
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.data});

  final HomeData data;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<HomeCubit>().load(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(
          left: AppSpacing.space16,
          right: AppSpacing.space16,
          top: AppSpacing.space16,
          bottom: 120,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            HomeHeader(
              userName: data.userName,
              onNotificationTap: () => context.push(AppRoutes.notifications),
            ),
            const SizedBox(height: AppSpacing.space16),
            PickupLocationCard(
              location: data.pickupLocation,
              onTap: () async {
                final cubit = context.read<HomeCubit>();
                final selectedLabel = await showPickupLocationSheet(context);
                if (selectedLabel != null) cubit.selectPickupLocation(selectedLabel);
              },
            ),
            if (data.banner != null) ...[
              const SizedBox(height: AppSpacing.space16),
              PromoBanner(
                title: data.banner!.title,
                subtitle: data.banner!.subtitle,
                // No promo destination is specified in the design.
                onClaimTap: () {},
              ),
            ],
            const SizedBox(height: AppSpacing.space16),
            AppButton(
              label: 'Schedule Pickup',
              icon: const AppIcon(AppIcons.addCircleSolid, size: 20, color: AppColors.textInverse),
              expand: true,
              onPressed: () => context.push(AppRoutes.createOrderSelectService),
            ),
            const SizedBox(height: AppSpacing.space16),
            ActiveOrderSection(order: data.activeOrder, onTap: () => context.go(AppRoutes.orders)),
            // Unlike Active Order (which always shows its own empty state —
            // there's always exactly one "current" order, or none), Quick
            // Reorder's whole section is hidden until there's real reorder
            // history — same treatment as the promo banner above.
            if (data.quickReorderItems.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space16),
              QuickReorderSection(
                items: data.quickReorderItems,
                // A reorder already implies the service, bag, and special
                // items, so it re-enters the flow at step 2 (Bag & Items)
                // rather than step 1 (Select Service), with that past order's
                // choices pre-selected.
                onItemTap: (item) => context.push(
                  AppRoutes.createOrderBagItems,
                  extra: CreateOrderPrefill(
                    serviceId: item.serviceId,
                    bagId: item.bagId,
                    specialItemQuantities: item.specialItemQuantities,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
