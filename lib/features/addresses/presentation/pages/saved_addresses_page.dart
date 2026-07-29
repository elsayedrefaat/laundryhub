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
import '../../../../routing/app_routes.dart';
import '../../domain/entities/saved_address.dart';
import '../cubit/addresses_cubit.dart';
import '../cubit/addresses_state.dart';
import '../widgets/address_card.dart';

/// Lists the user's saved pickup/delivery addresses, reached from the
/// Profile screen's "Saved addresses" row.
class SavedAddressesPage extends StatefulWidget {
  const SavedAddressesPage({super.key});

  @override
  State<SavedAddressesPage> createState() => _SavedAddressesPageState();
}

class _SavedAddressesPageState extends State<SavedAddressesPage> {
  @override
  void initState() {
    super.initState();
    context.read<AddressesCubit>().load();
  }

  void _openAddressForm({SavedAddress? existingAddress}) {
    context.push(AppRoutes.addAddress, extra: existingAddress);
  }

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding:
                  AppSpacing.pagePadding +
                  const EdgeInsets.only(top: AppSpacing.space16, bottom: AppSpacing.space16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const AppIcon(AppIcons.backArrow, size: 20, semanticLabel: 'Back'),
                  ),
                  const SizedBox(width: AppSpacing.space8),
                  Text(
                    'Saved Addresses',
                    style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<AddressesCubit, AddressesState>(
                builder: (context, state) {
                  return switch (state) {
                    AddressesInitial() || AddressesLoading() => const LoadingState(),
                    AddressesError(:final message) => ErrorState(
                      message: message,
                      onRetry: () => context.read<AddressesCubit>().load(),
                    ),
                    AddressesLoaded(:final addresses) when addresses.isEmpty => RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => context.read<AddressesCubit>().load(),
                      child: LayoutBuilder(
                        builder: (context, constraints) => SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(minHeight: constraints.maxHeight),
                            child: const Center(
                              child: EmptyState(
                                message: 'No saved addresses yet.',
                                icon: Icons.location_off_outlined,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    AddressesLoaded(:final addresses) => RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: () => context.read<AddressesCubit>().load(),
                      child: ListView.separated(
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: AppSpacing.pagePadding,
                        itemCount: addresses.length,
                        separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.space12),
                        itemBuilder: (context, index) {
                          final address = addresses[index];
                          return AddressCard(
                            address: address,
                            onEdit: () => _openAddressForm(existingAddress: address),
                          );
                        },
                      ),
                    ),
                  };
                },
              ),
            ),
            Padding(
              padding: AppSpacing.all16,
              child: AppButton(
                label: 'Add New Address',
                expand: true,
                variant: AppButtonVariant.outlinePrimary,
                icon: const AppIcon(AppIcons.location, size: 20, color: AppColors.primary),
                onPressed: _openAddressForm,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
