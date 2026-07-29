import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/empty_state.dart';
import '../../../../design_system/widgets/error_state.dart';
import '../../../../design_system/widgets/loading_state.dart';
import '../../../../design_system/widgets/selectable_card.dart';
import '../../../../design_system/widgets/step_progress_indicator.dart';
import '../../../../routing/app_routes.dart';
import '../../domain/entities/service_option.dart';
import '../cubit/create_order_cubit.dart';
import '../cubit/create_order_state.dart';

/// Create Order, step 1 — choose a service.
class SelectServicePage extends StatefulWidget {
  const SelectServicePage({super.key});

  @override
  State<SelectServicePage> createState() => _SelectServicePageState();
}

class _SelectServicePageState extends State<SelectServicePage> {
  @override
  void initState() {
    super.initState();
    context.read<CreateOrderCubit>().loadServiceOptions();
  }

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding:
              AppSpacing.pagePadding + const EdgeInsets.only(top: AppSpacing.space16, bottom: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    // An explicit destination, not context.pop(): go_router's
                    // pop() was found (via on-device testing) to unwind this
                    // whole ShellRoute-based flow in one call instead of
                    // going back one step at a time once more than one step
                    // deep, so every step in this flow names its predecessor
                    // outright rather than relying on pop's ambiguous depth.
                    onPressed: () => context.go(AppRoutes.home),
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
              const StepProgressIndicator(currentStep: 1),
              const SizedBox(height: AppSpacing.space16),
              Text(
                'What service do you need?',
                style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
              ),
              Text(
                'Select a service to start your fresh experience',
                style: typography.bodyB3Regular.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.space16),
              Expanded(
                child: BlocBuilder<CreateOrderCubit, CreateOrderState>(
                  // This section only ever changes with the service catalog
                  // itself or which one is selected — isolates it from
                  // unrelated emits (e.g. later steps' promo/pricing state).
                  buildWhen: (previous, current) =>
                      previous.serviceOptionsStatus != current.serviceOptionsStatus ||
                      previous.serviceOptions != current.serviceOptions ||
                      previous.errorMessage != current.errorMessage ||
                      previous.draft.selectedService != current.draft.selectedService,
                  builder: (context, state) {
                    return switch (state.serviceOptionsStatus) {
                      CatalogStatus.initial || CatalogStatus.loading => const LoadingState(),
                      CatalogStatus.error => ErrorState(
                        message: state.errorMessage ?? 'Something went wrong.',
                        onRetry: () => context.read<CreateOrderCubit>().loadServiceOptions(),
                      ),
                      CatalogStatus.loaded when state.serviceOptions.isEmpty => const Center(
                        child: EmptyState(
                          title: 'No services available',
                          message:
                              "Services aren't available in your area yet. Please check back soon.",
                          icon: Icons.shopping_bag_outlined,
                        ),
                      ),
                      CatalogStatus.loaded => GridView.builder(
                        // Two columns, sized from the actual available width
                        // (not a hardcoded card width) so this fits phones
                        // narrower than the Figma reference frame — the
                        // aspect ratio alone reproduces the card's original
                        // 171×180 proportions.
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: AppSpacing.space16,
                          mainAxisSpacing: AppSpacing.space12,
                          childAspectRatio: 171 / 180,
                        ),
                        itemCount: state.serviceOptions.length,
                        itemBuilder: (context, index) {
                          final service = state.serviceOptions[index];
                          return SelectableCard(
                            icon: AppIcon(_iconFor(service.iconType), size: 40),
                            title: service.title,
                            subtitle: service.subtitle,
                            isSelected: state.draft.selectedService?.id == service.id,
                            onTap: () => context.read<CreateOrderCubit>().selectService(service),
                          );
                        },
                      ),
                    };
                  },
                ),
              ),
              BlocBuilder<CreateOrderCubit, CreateOrderState>(
                buildWhen: (previous, current) =>
                    previous.draft.selectedService != current.draft.selectedService,
                builder: (context, state) {
                  return AppButton(
                    label: 'Select Bag',
                    expand: true,
                    trailingIcon: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 20,
                      color: AppColors.textInverse,
                    ),
                    onPressed: state.draft.selectedService == null
                        ? null
                        : () => context.push(AppRoutes.createOrderBagItems),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _iconFor(ServiceIconType type) => switch (type) {
    ServiceIconType.washAndIron => AppIcons.washAndIron,
    ServiceIconType.ironOnly => AppIcons.ironOnly,
    ServiceIconType.dryClean => AppIcons.dryClean,
    ServiceIconType.specialCare => AppIcons.specialCare,
  };
}
