import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/empty_state.dart';
import '../../../../routing/app_routes.dart';
import '../../domain/entities/order_line_item.dart';
import '../../domain/entities/order_status.dart';
import '../../domain/entities/tracked_order.dart';
import '../cubit/orders_cubit.dart';
import '../widgets/order_timeline_tile.dart';

/// Full-screen detail for a single order — either the live tracking view
/// (while [TrackedOrder.status] is [OrderStatus.inTransit]) or the
/// completed/cancelled receipt view, reached by tapping a card on the
/// Orders screen.
class OrderDetailPage extends StatefulWidget {
  const OrderDetailPage({super.key, required this.order});

  final TrackedOrder order;

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  late int? _rating = widget.order.rating;
  bool _isSubmittingRating = false;

  Future<void> _rate(int stars) async {
    final previous = _rating;
    setState(() {
      _rating = stars;
      _isSubmittingRating = true;
    });
    final updated = await context.read<OrdersCubit>().submitRating(
      orderNumber: widget.order.orderNumber,
      rating: stars,
    );
    if (!mounted) return;
    setState(() {
      _isSubmittingRating = false;
      if (updated == null) _rating = previous;
    });
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final typography = AppTypography.of(context);
    final isLive = order.status == OrderStatus.inTransit;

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
                  Expanded(
                    child: Text(
                      'Order #${order.orderNumber}',
                      style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (isLive)
                    TextButton(
                      // No receipt screen exists yet — see this feature's
                      // design gap note in docs/development/technical_debt.md.
                      onPressed: () {},
                      child: Text(
                        'Receipt',
                        style: typography.bodyB3Bold.copyWith(color: AppColors.primary),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: AppSpacing.pagePadding + const EdgeInsets.only(bottom: AppSpacing.space20),
                child: isLive
                    ? _LiveTrackingContent(order: order)
                    : _CompletedContent(
                        order: order,
                        rating: _rating,
                        isSubmittingRating: _isSubmittingRating,
                        onRate: _rate,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LiveTrackingContent extends StatelessWidget {
  const _LiveTrackingContent({required this.order});

  final TrackedOrder order;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _LiveTrackingHero(etaLabel: order.etaLabel),
        const SizedBox(height: AppSpacing.space20),
        for (var i = 0; i < order.timeline.length; i++)
          OrderTimelineTile(
            step: order.timeline[i],
            isFirst: i == 0,
            isLast: i == order.timeline.length - 1,
          ),
        const SizedBox(height: AppSpacing.space8),
        const _NeedHelpCard(),
      ],
    );
  }
}

/// The big hero map at the top of the live-tracking screen — same static
/// placeholder image + tint pattern as [OrderTimelineTile]'s inline
/// preview (see `docs/design-system/icons.md`), just larger and with the
/// ETA pill floating top-left instead of a centered "LIVE TRACKING" label.
class _LiveTrackingHero extends StatelessWidget {
  const _LiveTrackingHero({required this.etaLabel});

  final String? etaLabel;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return ClipRRect(
      borderRadius: AppRadius.circular16,
      child: SizedBox(
        height: 260,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(AppIcons.ordersLiveTrackingPlaceholder, fit: BoxFit.cover),
            if (etaLabel != null)
              Positioned(
                left: AppSpacing.space16,
                top: AppSpacing.space16,
                child: Container(
                  padding: AppSpacing.horizontal12 + AppSpacing.vertical8,
                  decoration: BoxDecoration(
                    color: AppColors.textInverse.withValues(alpha: 0.95),
                    borderRadius: AppRadius.circularFull,
                  ),
                  child: Text(
                    etaLabel!,
                    style: typography.bodyB4Bold.copyWith(color: AppColors.textPrimary),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NeedHelpCard extends StatelessWidget {
  const _NeedHelpCard();

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return AppCard(
      // No help/support screen exists yet — see the Profile screen's
      // design gap notes in docs/development/technical_debt.md, which this
      // reuses rather than logging a second entry for the same gap.
      onTap: () {},
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: AppColors.iconBackground,
              borderRadius: AppRadius.circular8,
            ),
            child: const Center(
              child: AppIcon(AppIcons.profileHelp, size: 20, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Need help with this order?',
                  style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                ),
                Text(
                  'Our team responds in minutes',
                  style: typography.bodyB5Regular.copyWith(color: AppColors.textSecondary),
                ),
              ],
            ),
          ),
          const AppIcon(AppIcons.profileChevronRight, size: 20, color: AppColors.textBlack),
        ],
      ),
    );
  }
}

class _CompletedContent extends StatelessWidget {
  const _CompletedContent({
    required this.order,
    required this.rating,
    required this.isSubmittingRating,
    required this.onRate,
  });

  final TrackedOrder order;
  final int? rating;
  final bool isSubmittingRating;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final isCancelled = order.status == OrderStatus.cancelled;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _StatusBanner(isCancelled: isCancelled, completedAtLabel: order.completedAtLabel),
        const SizedBox(height: AppSpacing.space16),
        _DetailCard(
          title: 'Service Details',
          child: order.items.isEmpty
              ? const Center(
                  child: EmptyState(
                    message: 'No line items found for this order.',
                    icon: Icons.info_outline,
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [for (final item in order.items) _LineItemRow(item: item)],
                ),
        ),
        const SizedBox(height: AppSpacing.space16),
        _DetailCard(
          title: 'Order Summary',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryRow(label: 'Subtotal', amount: order.subtotal),
              _SummaryRow(label: 'Shipping', amount: order.shipping),
              _SummaryRow(label: 'Tax', amount: order.tax),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.space8),
                child: Divider(height: 1, color: AppColors.borderSubtle),
              ),
              _SummaryRow(label: 'Total', amount: order.total, isTotal: true),
            ],
          ),
        ),
        if (!isCancelled) ...[
          const SizedBox(height: AppSpacing.space20),
          _RatingRow(rating: rating, isSubmitting: isSubmittingRating, onRate: onRate),
        ],
        const SizedBox(height: AppSpacing.space20),
        AppButton(
          label: 'Reorder',
          expand: true,
          onPressed: () => context.push(AppRoutes.createOrderSelectService),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.isCancelled, required this.completedAtLabel});

  final bool isCancelled;
  final String? completedAtLabel;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final color = isCancelled ? AppColors.error : AppColors.successStrong;

    return Container(
      padding: AppSpacing.all12,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: AppRadius.circular12,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            child: Icon(
              isCancelled ? Icons.close : Icons.check,
              size: 18,
              color: AppColors.textInverse,
            ),
          ),
          const SizedBox(width: AppSpacing.space12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                isCancelled ? 'Cancelled' : 'Delivered',
                style: typography.bodyB3Bold.copyWith(color: color),
              ),
              if (completedAtLabel != null)
                Text(
                  completedAtLabel!,
                  style: typography.bodyB5Regular.copyWith(color: AppColors.textSecondary),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DetailCard extends StatelessWidget {
  const _DetailCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary)),
          const SizedBox(height: AppSpacing.space12),
          child,
        ],
      ),
    );
  }
}

class _LineItemRow extends StatelessWidget {
  const _LineItemRow({required this.item});

  final OrderLineItem item;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              item.label,
              style: typography.bodyB4Regular.copyWith(color: AppColors.textSecondary),
            ),
          ),
          Text(
            '\$${item.price.toStringAsFixed(0)}',
            style: typography.bodyB4Bold.copyWith(color: AppColors.textPrimary),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.amount, this.isTotal = false});

  final String label;
  final double amount;
  final bool isTotal;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final labelStyle = isTotal
        ? typography.bodyB3Bold.copyWith(color: AppColors.textPrimary)
        : typography.bodyB4Regular.copyWith(color: AppColors.textSecondary);
    final amountStyle = isTotal
        ? typography.bodyB3Bold.copyWith(color: AppColors.primary)
        : typography.bodyB4Bold.copyWith(color: AppColors.textPrimary);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.space4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: labelStyle)),
          Text('\$${amount.toStringAsFixed(2)}', style: amountStyle),
        ],
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.rating, required this.isSubmitting, required this.onRate});

  final int? rating;
  final bool isSubmitting;
  final ValueChanged<int> onRate;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Row(
      children: [
        for (var star = 1; star <= 5; star++)
          IconButton(
            // No Figma star-rating icon exists for this screen (plain
            // mockup, no Figma node) — Material's built-in glyphs are the
            // established fallback (see docs/design-system/icons.md).
            onPressed: isSubmitting ? null : () => onRate(star),
            icon: Icon(
              rating != null && star <= rating! ? Icons.star : Icons.star_border,
              color: AppColors.warning,
            ),
          ),
        const SizedBox(width: AppSpacing.space4),
        Text(
          'Rate this order',
          style: typography.bodyB4Regular.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}
