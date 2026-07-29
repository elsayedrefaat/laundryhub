import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/utils/date_labels.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/shadows/app_shadows.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/empty_state.dart';
import '../../../../design_system/widgets/step_progress_indicator.dart';
import '../../../../di/injection_container.dart' as di;
import '../../../../routing/app_routes.dart';
import '../../../home/presentation/cubit/home_cubit.dart';
import '../../domain/entities/create_order_draft.dart';
import '../cubit/create_order_cubit.dart';
import '../cubit/create_order_state.dart';
import '../widgets/order_confirmation_dialog.dart';
import '../widgets/promo_code_field.dart';

/// Create Order, step 4 — review everything and confirm.
class ReviewPage extends StatefulWidget {
  const ReviewPage({super.key});

  @override
  State<ReviewPage> createState() => _ReviewPageState();
}

class _ReviewPageState extends State<ReviewPage> {
  bool _isConfirming = false;

  @override
  void initState() {
    super.initState();
    context.read<CreateOrderCubit>().loadDefaultAddress();
  }

  /// Sends the user to Saved Addresses to add/pick one, then re-resolves the
  /// default address on return — the same cubit instance survives the
  /// push/pop (it's provided above the whole Create Order shell), so this
  /// just refreshes [CreateOrderState.defaultAddress] in place.
  Future<void> _addOrChangeAddress() async {
    final cubit = context.read<CreateOrderCubit>();
    await context.push(AppRoutes.savedAddresses);
    if (!mounted) return;
    cubit.loadDefaultAddress();
  }

  /// Places the order against the signed-in user's default saved address
  /// (see `CreateOrderCubit.submitOrder`) — success shows the same
  /// [OrderConfirmationDialog] as before; failure (e.g. no saved address
  /// yet) surfaces the real error instead of a fabricated success.
  Future<void> _confirm() async {
    setState(() => _isConfirming = true);
    final result = await context.read<CreateOrderCubit>().submitOrder();
    if (!mounted) return;
    setState(() => _isConfirming = false);

    result.match(
      (failure) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message))),
      (_) {
        // Home's HomeCubit is a shared singleton living inside a
        // StatefulShellRoute.indexedStack (see AppShell) — it only loads
        // once on first visit and never re-runs its own initState just
        // because the user switches back to that tab, so the just-placed
        // order needs to be pushed to it explicitly here, rather than
        // relying on Home to notice on its own.
        di.getIt<HomeCubit>().load();
        showDialog<void>(
          context: context,
          builder: (dialogContext) => OrderConfirmationDialog(
            onTrackOrder: () {
              Navigator.of(dialogContext).pop();
              context.go(AppRoutes.orders);
            },
            onBackToHome: () {
              Navigator.of(dialogContext).pop();
              context.go(AppRoutes.home);
            },
          ),
        );
      },
    );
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
                          onPressed: () => context.go(AppRoutes.createOrderSchedule),
                          icon: const AppIcon(AppIcons.backArrow, size: 20, semanticLabel: 'Back'),
                        ),
                        const SizedBox(width: AppSpacing.space8),
                        BlocBuilder<CreateOrderCubit, CreateOrderState>(
                          buildWhen: (previous, current) =>
                              previous.defaultAddress != current.defaultAddress,
                          builder: (context, state) => Text(
                            state.defaultAddress?.label ?? 'Review Order',
                            style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space16),
                    const StepProgressIndicator(currentStep: 4),
                    const SizedBox(height: AppSpacing.space16),
                    BlocBuilder<CreateOrderCubit, CreateOrderState>(
                      builder: (context, state) {
                        final draft = state.draft;
                        final selectedItems = draft.specialItems
                            .where((item) => item.quantity > 0)
                            .toList();

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _SectionHeader(
                              title: 'Delivery Address',
                              actionLabel: 'Change',
                              onTap: _addOrChangeAddress,
                            ),
                            const SizedBox(height: AppSpacing.space12),
                            if (state.defaultAddress case final address?)
                              _InfoCard(
                                icon: AppIcons.location,
                                title: address.label,
                                subtitle: address.formattedAddress,
                              )
                            else if (state.defaultAddressStatus == CatalogStatus.loaded)
                              EmptyState(
                                message: 'Add a delivery address before you can place this order.',
                                icon: Icons.location_on_outlined,
                                action: AppButton(
                                  label: 'Add Address',
                                  icon: const AppIcon(
                                    AppIcons.location,
                                    size: 20,
                                    color: AppColors.textInverse,
                                  ),
                                  onPressed: _addOrChangeAddress,
                                ),
                              ),
                            const SizedBox(height: AppSpacing.space20),
                            _SectionHeader(
                              title: 'Services Details',
                              actionLabel: 'Edit',
                              onTap: () => context.go(AppRoutes.createOrderBagItems),
                            ),
                            const SizedBox(height: AppSpacing.space12),
                            if (draft.selectedBag case final bag?)
                              _PricedRow(
                                icon: AppIcons.laundryBag,
                                title: bag.title,
                                subtitle: bag.subtitle,
                                price: bag.price,
                              ),
                            for (final item in selectedItems) ...[
                              const SizedBox(height: AppSpacing.space12),
                              _PricedRow(
                                icon: AppIcons.laundryBag,
                                title: item.name,
                                subtitle: '${item.quantity}x',
                                price: item.price * item.quantity,
                              ),
                            ],
                            const SizedBox(height: AppSpacing.space20),
                            Text(
                              'Schedule',
                              style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
                            ),
                            const SizedBox(height: AppSpacing.space12),
                            _ScheduleSummaryCard(
                              pickupLabel: draft.pickup == null
                                  ? '—'
                                  : '${DateLabels.mediumDate(draft.pickup!.date)}, ${draft.pickup!.timeLabel}',
                              deliveryLabel: draft.delivery == null
                                  ? '—'
                                  : '${DateLabels.mediumDate(draft.delivery!.date)}, ${draft.delivery!.timeLabel}',
                            ),
                            const SizedBox(height: AppSpacing.space20),
                            PromoCodeField(
                              status: state.promoStatus,
                              errorMessage: state.promoError,
                              onApply: (code) =>
                                  context.read<CreateOrderCubit>().applyPromoCode(code),
                            ),
                            const SizedBox(height: AppSpacing.space20),
                            _PriceBreakdown(
                              draft: draft,
                              pricingStatus: state.pricingStatus,
                              onRetry: () => context.read<CreateOrderCubit>().loadPricing(),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            Container(
              padding: AppSpacing.all16,
              decoration: const BoxDecoration(
                color: AppColors.surface,
                border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
              ),
              child: SafeArea(
                top: false,
                child: AppButton(
                  label: _isConfirming ? 'Placing order...' : 'Confirm',
                  expand: true,
                  trailingIcon: const Icon(
                    Icons.check_circle_outline,
                    size: 20,
                    color: AppColors.textInverse,
                  ),
                  onPressed: _isConfirming ? null : _confirm,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.actionLabel, required this.onTap});

  final String title;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary)),
        GestureDetector(
          onTap: onTap,
          child: Text(actionLabel, style: typography.bodyB5Bold.copyWith(color: AppColors.primary)),
        ),
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.subtitle});

  final String icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return Container(
      width: double.infinity,
      padding: AppSpacing.horizontal12 + AppSpacing.vertical16,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circular16,
        border: Border.all(color: AppColors.border, width: 0.2),
        boxShadow: AppShadows.decorative,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.iconBackground,
              borderRadius: AppRadius.circular8,
            ),
            child: Center(child: AppIcon(icon, size: 20, color: AppColors.textPrimary)),
          ),
          const SizedBox(width: AppSpacing.space8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary)),
              Text(
                subtitle,
                style: typography.bodyB4Medium.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PricedRow extends StatelessWidget {
  const _PricedRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.price,
  });

  final String icon;
  final String title;
  final String subtitle;
  final double price;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return Container(
      width: double.infinity,
      padding: AppSpacing.all12,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circular16,
        border: Border.all(color: AppColors.border, width: 0.2),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          Container(
            width: 53,
            height: 53,
            decoration: const BoxDecoration(
              color: AppColors.iconBackground,
              borderRadius: AppRadius.circular16,
            ),
            child: Center(child: AppIcon(icon, size: 30)),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary)),
                Text(
                  subtitle,
                  style: typography.bodyB5Medium.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          Text(
            '\$${price.toStringAsFixed(0)}',
            style: typography.bodyB1Bold.copyWith(color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _ScheduleSummaryCard extends StatelessWidget {
  const _ScheduleSummaryCard({required this.pickupLabel, required this.deliveryLabel});

  final String pickupLabel;
  final String deliveryLabel;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return Container(
      width: double.infinity,
      padding: AppSpacing.all16,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circular16,
        border: Border.all(color: AppColors.border, width: 0.2),
        boxShadow: AppShadows.decorative,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Pickup', style: typography.bodyB5Regular.copyWith(color: AppColors.textSecondary)),
          Text(pickupLabel, style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppSpacing.space12),
          Text(
            'Delivery',
            style: typography.bodyB5Regular.copyWith(color: AppColors.textSecondary),
          ),
          Text(deliveryLabel, style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}

class _PriceBreakdown extends StatelessWidget {
  const _PriceBreakdown({required this.draft, required this.pricingStatus, required this.onRetry});

  final CreateOrderDraft draft;

  /// Whether server pricing (shipping/tax) has loaded. Until it has, the
  /// shipping/tax/total rows are shown as a skeleton rather than computed from
  /// the draft's placeholder defaults, so the displayed total never disagrees
  /// with the server-authoritative one.
  final CatalogStatus pricingStatus;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    Widget shell(Widget child) => Container(
      width: double.infinity,
      padding: AppSpacing.all16,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circular16,
        border: Border.all(color: AppColors.border, width: 0.2),
      ),
      child: child,
    );

    if (pricingStatus == CatalogStatus.error) {
      return shell(
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                "Couldn't load pricing.",
                style: typography.bodyB3Regular.copyWith(color: AppColors.error),
              ),
            ),
            GestureDetector(
              onTap: onRetry,
              child: Text('Retry', style: typography.bodyB3Bold.copyWith(color: AppColors.primary)),
            ),
          ],
        ),
      );
    }

    if (pricingStatus != CatalogStatus.loaded) {
      // Skeleton: subtotal is real, but shipping/tax/total need server pricing.
      return shell(
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 4; i++) ...[
              const _SkeletonRow(),
              if (i < 3) const SizedBox(height: AppSpacing.space12),
            ],
          ],
        ),
      );
    }

    Widget row(String label, String value, {bool isTotal = false}) {
      final style = isTotal
          ? typography.bodyB1Bold.copyWith(color: AppColors.textPrimary)
          : typography.bodyB3Regular.copyWith(color: AppColors.textSecondary);
      final valueStyle = isTotal
          ? typography.bodyB1Bold.copyWith(color: AppColors.primary)
          : typography.bodyB3Regular.copyWith(color: AppColors.textPrimary);
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: style),
            Text(value, style: valueStyle),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: AppSpacing.all16,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circular16,
        border: Border.all(color: AppColors.border, width: 0.2),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          row('Subtotal', '\$${draft.subtotal.toStringAsFixed(2)}'),
          row('Shipping', '\$${draft.shipping.toStringAsFixed(2)}'),
          row('Tax', '\$${draft.tax.toStringAsFixed(2)}'),
          if (draft.promoDiscount > 0)
            row('Promo (${draft.promoCode})', '-\$${draft.promoDiscount.toStringAsFixed(2)}'),
          const Divider(color: AppColors.divider),
          row('Total', '\$${draft.total.toStringAsFixed(2)}', isTotal: true),
        ],
      ),
    );
  }
}

/// A single shimmer-less skeleton row used while server pricing loads.
class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    Widget bar(double width) => Container(
      width: width,
      height: 12,
      decoration: const BoxDecoration(
        color: AppColors.disabledTrack,
        borderRadius: AppRadius.circular8,
      ),
    );
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [bar(80), bar(48)]);
  }
}
