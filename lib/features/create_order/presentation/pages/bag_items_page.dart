import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/empty_state.dart';
import '../../../../design_system/widgets/error_state.dart';
import '../../../../design_system/widgets/loading_state.dart';
import '../../../../design_system/widgets/step_progress_indicator.dart';
import '../../../../routing/app_routes.dart';
import '../../../../routing/create_order_prefill.dart';
import '../cubit/create_order_cubit.dart';
import '../cubit/create_order_state.dart';
import '../widgets/bag_option_tile.dart';
import '../widgets/special_item_row.dart';

/// Create Order, step 2 — choose a bag size and optional special items.
///
/// [prefill], when set (Home's Quick Reorder cards jump straight here),
/// restores that past order's service/bag/item selections instead of
/// starting the step blank. Passed in from the route's `builder` — same
/// pattern as [AppRoutes.orderDetail] and friends — rather than read back
/// out of [GoRouterState] here, since this page lives inside a [ShellRoute].
class BagItemsPage extends StatefulWidget {
  const BagItemsPage({super.key, this.prefill});

  final CreateOrderPrefill? prefill;

  @override
  State<BagItemsPage> createState() => _BagItemsPageState();
}

class _BagItemsPageState extends State<BagItemsPage> {
  late bool _showSpecialItems;

  @override
  void initState() {
    super.initState();
    final prefill = widget.prefill;
    // Pre-expand so a reorder's special items (e.g. a blanket) are visible
    // right away instead of hidden behind the collapsed section.
    _showSpecialItems = prefill?.specialItemQuantities.isNotEmpty ?? false;
    if (prefill != null) {
      context.read<CreateOrderCubit>().applyPrefill(prefill);
    } else {
      context.read<CreateOrderCubit>().loadBagAndItems();
    }
  }

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding:
                    AppSpacing.pagePadding +
                    const EdgeInsets.only(top: AppSpacing.space16, bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        IconButton(
                          // Explicit destination — see select_service_page's
                          // back button for why this doesn't use pop().
                          onPressed: () => context.go(AppRoutes.createOrderSelectService),
                          icon: const AppIcon(AppIcons.backArrow, size: 20, semanticLabel: 'Back'),
                        ),
                        const SizedBox(width: AppSpacing.space8),
                        Text(
                          'Home, 165 Almaza',
                          style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    const StepProgressIndicator(currentStep: 2),
                    const SizedBox(height: AppSpacing.space16),
                    Text(
                      'Choose your bag size',
                      style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
                    ),
                    Text(
                      'Select the bag that fits your laundry',
                      style: typography.bodyB3Regular.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    BlocBuilder<CreateOrderCubit, CreateOrderState>(
                      // Isolated from the special-items list below (and the
                      // summary bar) so adjusting an item's quantity doesn't
                      // rebuild this whole bag-tile list too.
                      buildWhen: (previous, current) =>
                          previous.bagOptionsStatus != current.bagOptionsStatus ||
                          previous.bagOptions != current.bagOptions ||
                          previous.errorMessage != current.errorMessage ||
                          previous.draft.selectedBag != current.draft.selectedBag,
                      builder: (context, state) {
                        if (state.bagOptionsStatus == CatalogStatus.error) {
                          return ErrorState(
                            message: state.errorMessage ?? 'Something went wrong.',
                            onRetry: () => context.read<CreateOrderCubit>().loadBagAndItems(),
                          );
                        }
                        if (state.bagOptionsStatus != CatalogStatus.loaded) {
                          return const LoadingState();
                        }
                        if (state.bagOptions.isEmpty) {
                          return const AppCard(
                            child: EmptyState(
                              message: 'No bag sizes to show right now.',
                              icon: Icons.info_outline,
                            ),
                          );
                        }
                        return Column(
                          children: [
                            for (final bag in state.bagOptions) ...[
                              BagOptionTile(
                                bag: bag,
                                isSelected: state.draft.selectedBag?.id == bag.id,
                                onTap: () => context.read<CreateOrderCubit>().selectBag(bag),
                              ),
                              const SizedBox(height: AppSpacing.space12),
                            ],
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.space8),
                    InkWell(
                      onTap: () => setState(() => _showSpecialItems = !_showSpecialItems),
                      child: Padding(
                        padding: AppSpacing.vertical8,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '+ Add Special Items',
                                      style: typography.bodyB3Bold.copyWith(
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.space8),
                                    Text(
                                      '(optional)',
                                      style: typography.bodyB4Medium.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                AppIcon(
                                  AppIcons.addCircleSolid,
                                  size: 24,
                                  color: _showSpecialItems ? AppColors.textSecondary : null,
                                ),
                              ],
                            ),
                            Text(
                              'Blankets, Curtains, Carpet and Bulky items',
                              style: typography.bodyB5Regular.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_showSpecialItems) ...[
                      const SizedBox(height: AppSpacing.space12),
                      BlocBuilder<CreateOrderCubit, CreateOrderState>(
                        buildWhen: (previous, current) =>
                            previous.specialItemsStatus != current.specialItemsStatus ||
                            previous.draft.specialItems != current.draft.specialItems,
                        builder: (context, state) {
                          if (state.specialItemsStatus == CatalogStatus.loaded &&
                              state.draft.specialItems.isEmpty) {
                            return const AppCard(
                              child: EmptyState(
                                message: 'No special items available right now.',
                                icon: Icons.info_outline,
                              ),
                            );
                          }
                          return Column(
                            children: [
                              for (final item in state.draft.specialItems) ...[
                                SpecialItemRow(
                                  item: item,
                                  onQuantityChanged: (quantity) => context
                                      .read<CreateOrderCubit>()
                                      .updateSpecialItemQuantity(item.id, quantity),
                                ),
                                const SizedBox(height: AppSpacing.space12),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const _OrderSummaryBar(),
          ],
        ),
      ),
    );
  }
}

class _OrderSummaryBar extends StatelessWidget {
  const _OrderSummaryBar();

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return BlocBuilder<CreateOrderCubit, CreateOrderState>(
      buildWhen: (previous, current) =>
          previous.draft.selectedBag != current.draft.selectedBag ||
          previous.draft.specialItems != current.draft.specialItems,
      builder: (context, state) {
        final bag = state.draft.selectedBag;
        final selectedItems = state.draft.specialItems.where((item) => item.quantity > 0);
        final summaryLabel = bag == null
            ? 'No bag selected'
            : [
                bag.title,
                ...selectedItems.map((item) => '${item.quantity}x ${item.name}'),
              ].join(' & ');
        return Container(
          padding: AppSpacing.all16,
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Order Summary',
                            style: typography.bodyB5Regular.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            summaryLabel,
                            style: typography.bodyB4Bold.copyWith(color: AppColors.textPrimary),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Est. Total',
                          style: typography.bodyB5Regular.copyWith(color: AppColors.textSecondary),
                        ),
                        Text(
                          '\$${state.draft.subtotal.toStringAsFixed(0)}',
                          style: typography.bodyB2Bold.copyWith(color: AppColors.primary),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space8),
                AppButton(
                  label: 'Schedule Pickup',
                  expand: true,
                  trailingIcon: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 20,
                    color: AppColors.textInverse,
                  ),
                  onPressed: bag == null ? null : () => context.push(AppRoutes.createOrderSchedule),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
