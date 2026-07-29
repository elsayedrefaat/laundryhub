import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/profile_data.dart';
import '../cubit/profile_cubit.dart';

/// Password/biometric/2FA settings. Reached from the Profile screen's
/// "Security" row.
class SecurityPage extends StatefulWidget {
  const SecurityPage({super.key, required this.profile});

  final ProfileData profile;

  @override
  State<SecurityPage> createState() => _SecurityPageState();
}

class _SecurityPageState extends State<SecurityPage> {
  late bool _faceIdEnabled = widget.profile.faceIdEnabled;
  late bool _twoFactorEnabled = widget.profile.twoFactorEnabled;

  Future<void> _persist() => context.read<ProfileCubit>().updateSecuritySettings(
    faceIdEnabled: _faceIdEnabled,
    twoFactorEnabled: _twoFactorEnabled,
  );

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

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
                  Text(
                    'Security',
                    style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            Padding(
              padding: AppSpacing.pagePadding,
              child: Column(
                children: [
                  _SecurityRow(
                    label: 'Change password',
                    // No change-password screen exists yet — see this
                    // feature's design gap note in
                    // docs/development/technical_debt.md.
                    trailing: const AppIcon(
                      AppIcons.profileChevronRight,
                      size: 20,
                      color: AppColors.textBlack,
                    ),
                    onTap: () {},
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  _SecurityRow(
                    label: 'Face ID / Touch ID',
                    trailing: Switch(
                      value: _faceIdEnabled,
                      activeTrackColor: AppColors.primary,
                      onChanged: (value) {
                        setState(() => _faceIdEnabled = value);
                        _persist();
                      },
                    ),
                    onTap: () {
                      setState(() => _faceIdEnabled = !_faceIdEnabled);
                      _persist();
                    },
                  ),
                  const SizedBox(height: AppSpacing.space12),
                  _SecurityRow(
                    label: 'Two-factor authentication',
                    trailing: Switch(
                      value: _twoFactorEnabled,
                      activeTrackColor: AppColors.primary,
                      onChanged: (value) {
                        setState(() => _twoFactorEnabled = value);
                        _persist();
                      },
                    ),
                    onTap: () {
                      setState(() => _twoFactorEnabled = !_twoFactorEnabled);
                      _persist();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SecurityRow extends StatelessWidget {
  const _SecurityRow({required this.label, required this.trailing, required this.onTap});

  final String label;
  final Widget trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.circular12,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.circular12,
        child: Container(
          padding: AppSpacing.all16,
          decoration: BoxDecoration(
            borderRadius: AppRadius.circular12,
            border: Border.all(color: AppColors.border, width: 0.2),
          ),
          child: Row(
            children: [
              const AppIcon(AppIcons.profileSecurityCheck, size: 20, color: AppColors.textBlack),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Text(
                  label,
                  style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                ),
              ),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}
