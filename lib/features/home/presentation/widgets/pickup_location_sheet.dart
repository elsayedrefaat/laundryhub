import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../../../../design_system/widgets/empty_state.dart';
import '../../../../design_system/widgets/error_state.dart';
import '../../../../design_system/widgets/loading_state.dart';
import '../../../../di/injection_container.dart' as di;
import '../../../../routing/app_routes.dart';
import '../../../addresses/domain/entities/saved_address.dart';
import '../../../addresses/presentation/cubit/addresses_cubit.dart';
import '../../../addresses/presentation/cubit/addresses_state.dart';

/// Opens a bottom sheet letting the user pick one of their saved addresses
/// as the Home screen's pickup location, resolving with the chosen label
/// (or `null` if dismissed without a selection).
Future<String?> showPickupLocationSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    // Home now lives inside a StatefulShellRoute branch, with its own
    // nested Navigator — showing the sheet on that navigator would paint
    // it *under* AppShell's persistent BottomNavBar (the outer Stack's
    // last, topmost child). Routing it through the root navigator instead
    // makes it overlay the whole screen, nav bar included, as intended.
    useRootNavigator: true,
    builder: (_) => BlocProvider(
      create: (_) => di.getIt<AddressesCubit>()..load(),
      child: const _PickupLocationSheet(),
    ),
  );
}

class _PickupLocationSheet extends StatelessWidget {
  const _PickupLocationSheet();

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return SafeArea(
      child: Container(
        margin: AppSpacing.all16,
        padding: AppSpacing.all16,
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.circular16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Choose pickup location',
              style: typography.bodyB2Bold.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.space16),
            BlocBuilder<AddressesCubit, AddressesState>(
              builder: (context, state) {
                return switch (state) {
                  AddressesInitial() || AddressesLoading() => const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.space20),
                    child: LoadingState(),
                  ),
                  AddressesError(:final message) => ErrorState(
                    message: message,
                    onRetry: () => context.read<AddressesCubit>().load(),
                  ),
                  AddressesLoaded(:final addresses) when addresses.isEmpty => EmptyState(
                    title: 'No saved addresses yet',
                    message: 'Add an address so we know where to pick up.',
                    icon: Icons.location_on_outlined,
                    action: AppButton(
                      label: 'Add New Address',
                      expand: true,
                      icon: const AppIcon(
                        AppIcons.location,
                        size: 20,
                        color: AppColors.textInverse,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        context.push(AppRoutes.addAddress);
                      },
                    ),
                  ),
                  AddressesLoaded(:final addresses) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final address in addresses)
                        _PickupLocationOption(
                          address: address,
                          onTap: () => Navigator.of(context).pop(address.label),
                        ),
                    ],
                  ),
                };
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _PickupLocationOption extends StatelessWidget {
  const _PickupLocationOption({required this.address, required this.onTap});

  final SavedAddress address;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.circular12,
        child: Padding(
          padding: AppSpacing.vertical12,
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
                  child: AppIcon(AppIcons.location, size: 20, color: AppColors.primary),
                ),
              ),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      address.label,
                      style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                    ),
                    Text(
                      address.formattedAddress,
                      style: typography.bodyB4Regular.copyWith(color: AppColors.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
