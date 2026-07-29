import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/error_state.dart';
import '../../../../design_system/widgets/loading_state.dart';
import '../../../../features/auth/presentation/cubit/auth_cubit.dart';
import '../../../../routing/app_routes.dart';
import '../../domain/entities/profile_data.dart';
import '../cubit/profile_cubit.dart';
import '../cubit/profile_state.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu_row.dart';
import '../widgets/profile_section_card.dart';
import '../widgets/profile_stats_card.dart';

/// The Profile screen — account info, activity, and preferences.
///
/// Assumes a [ProfileCubit] is already provided above it in the widget tree
/// (see `lib/di/`), and triggers the initial load itself.
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  @override
  void initState() {
    super.initState();
    context.read<ProfileCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (context, state) {
          return switch (state) {
            ProfileInitial() || ProfileLoading() => const LoadingState(),
            ProfileError(:final message) => ErrorState(
              message: message,
              onRetry: () => context.read<ProfileCubit>().load(),
            ),
            ProfileLoaded(:final data) => _ProfileContent(data: data),
          };
        },
      ),
    );
  }
}

class _ProfileContent extends StatelessWidget {
  const _ProfileContent({required this.data});

  final ProfileData data;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<ProfileCubit>().load(),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileHeader(name: data.name),
            Padding(
              padding:
                  AppSpacing.pagePadding +
                  const EdgeInsets.only(top: AppSpacing.space20, bottom: 120),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileStatsCard(
                    ordersCount: data.ordersCount,
                    membershipTier: data.membershipTier,
                    nextPickupLabel: data.nextPickupLabel,
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  ProfileSectionCard(
                    title: 'Account',
                    rows: [
                      // No Payment Methods screen exists yet — see the
                      // Profile screen's design gap notes in
                      // docs/development/technical_debt.md. Edit Profile and
                      // Saved Addresses are both wired to real screens below.
                      ProfileMenuRow(
                        icon: AppIcons.profilePencilEdit,
                        title: 'Edit profile',
                        subtitle: 'Name, phone & photo',
                        onTap: () => context.push(AppRoutes.editProfile, extra: data),
                      ),
                      ProfileMenuRow(
                        icon: AppIcons.location,
                        title: 'Saved addresses',
                        subtitle: 'Home, Work',
                        onTap: () => context.push(AppRoutes.savedAddresses),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceSelected,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                '${data.savedAddressesCount}',
                                style: typography.bodyB5Bold.copyWith(color: AppColors.primary),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space8),
                            const AppIcon(
                              AppIcons.profileChevronRight,
                              size: 20,
                              color: AppColors.textBlack,
                            ),
                          ],
                        ),
                      ),
                      ProfileMenuRow(
                        icon: AppIcons.profilePayment,
                        title: 'Payment methods',
                        subtitle: data.paymentMethodLabel,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  ProfileSectionCard(
                    title: 'Activity',
                    rows: [
                      ProfileMenuRow(
                        icon: AppIcons.profileFile,
                        title: 'Order history',
                        subtitle: '${data.ordersCount} completed orders',
                        onTap: () => context.go(AppRoutes.orders),
                      ),
                      ProfileMenuRow(
                        icon: AppIcons.profileHelp,
                        title: 'Help & support',
                        subtitle: 'FAQ, chat, call',
                        onTap: () => context.push(AppRoutes.helpSupport),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  ProfileSectionCard(
                    title: 'Preferences',
                    rows: [
                      ProfileMenuRow(
                        icon: AppIcons.notification,
                        title: 'Notifications',
                        subtitle: 'Order updates, promos',
                        trailing: Switch(
                          value: data.notificationsEnabled,
                          activeTrackColor: AppColors.primary,
                          onChanged: (_) => context.read<ProfileCubit>().toggleNotifications(),
                        ),
                        onTap: () => context.read<ProfileCubit>().toggleNotifications(),
                      ),
                      ProfileMenuRow(
                        icon: AppIcons.profileGlobe,
                        title: 'Language',
                        onTap: () => context.push(AppRoutes.language, extra: data),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(color: AppColors.border, width: 0.2),
                              ),
                              child: Text(
                                data.language,
                                style: typography.bodyB5Medium.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.space8),
                            const AppIcon(
                              AppIcons.profileChevronRight,
                              size: 20,
                              color: AppColors.textBlack,
                            ),
                          ],
                        ),
                      ),
                      ProfileMenuRow(
                        icon: AppIcons.profileSecurityCheck,
                        title: 'Security',
                        subtitle: 'Password, biometrics',
                        onTap: () => context.push(AppRoutes.security, extra: data),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  Center(
                    child: TextButton(
                      onPressed: () => _logout(context),
                      child: Text(
                        'Log out',
                        style: typography.bodyB3Medium.copyWith(color: AppColors.error),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space8),
                  Text(
                    data.appVersion,
                    textAlign: TextAlign.center,
                    style: typography.bodyB5Regular.copyWith(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(BuildContext context) async {
    final result = await context.read<AuthCubit>().logout();
    if (!context.mounted) return;

    result.match(
      (failure) => ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(failure.message))),
      (_) => context.go(AppRoutes.login),
    );
  }
}
