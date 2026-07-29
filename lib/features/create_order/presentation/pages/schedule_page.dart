import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/step_progress_indicator.dart';
import '../../../../routing/app_routes.dart';
import '../cubit/create_order_cubit.dart';
import '../cubit/create_order_state.dart';
import '../widgets/schedule_section.dart';

/// Create Order, step 3 — choose pickup and delivery date/time.
class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  static List<DateTime> _sevenDaysFrom(DateTime start) =>
      List.generate(7, (i) => DateTime(start.year, start.month, start.day + i));

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final pickupDates = _sevenDaysFrom(DateTime.now());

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
                          onPressed: () => context.go(AppRoutes.createOrderBagItems),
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
                    const StepProgressIndicator(currentStep: 3),
                    const SizedBox(height: AppSpacing.space16),
                    BlocBuilder<CreateOrderCubit, CreateOrderState>(
                      buildWhen: (previous, current) =>
                          previous.draft.pickup != current.draft.pickup,
                      builder: (context, state) {
                        return ScheduleSection(
                          title: 'Pickup Date & Time',
                          subtitle: 'When should we pick up your laundry?',
                          dates: pickupDates,
                          selectedSlot: state.draft.pickup,
                          onSlotSelected: (slot) =>
                              context.read<CreateOrderCubit>().selectPickup(slot),
                        );
                      },
                    ),
                    const SizedBox(height: AppSpacing.space20),
                    const Divider(color: AppColors.divider),
                    const SizedBox(height: AppSpacing.space20),
                    BlocBuilder<CreateOrderCubit, CreateOrderState>(
                      buildWhen: (previous, current) =>
                          previous.draft.pickup != current.draft.pickup ||
                          previous.draft.delivery != current.draft.delivery,
                      builder: (context, state) {
                        // Delivery's visible date window always starts the
                        // day after the selected pickup date — it can never
                        // show a date the user isn't actually allowed to
                        // pick (see CreateOrderCubit.selectDelivery).
                        final earliestDelivery = CreateOrderCubit.earliestDeliveryDateFor(
                          state.draft.pickup?.date ?? DateTime.now(),
                        );
                        return ScheduleSection(
                          title: 'Delivery Date & Time',
                          subtitle: 'When would you like your laundry delivered?',
                          dates: _sevenDaysFrom(earliestDelivery),
                          selectedSlot: state.draft.delivery,
                          onSlotSelected: (slot) =>
                              context.read<CreateOrderCubit>().selectDelivery(slot),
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
                child: BlocBuilder<CreateOrderCubit, CreateOrderState>(
                  buildWhen: (previous, current) =>
                      previous.draft.pickup != current.draft.pickup ||
                      previous.draft.delivery != current.draft.delivery,
                  builder: (context, state) {
                    final canContinue = state.draft.pickup != null && state.draft.delivery != null;
                    return AppButton(
                      label: 'Review Order',
                      expand: true,
                      trailingIcon: const Icon(
                        Icons.arrow_forward_rounded,
                        size: 20,
                        color: AppColors.textInverse,
                      ),
                      onPressed: canContinue
                          ? () => context.push(AppRoutes.createOrderReview)
                          : null,
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
