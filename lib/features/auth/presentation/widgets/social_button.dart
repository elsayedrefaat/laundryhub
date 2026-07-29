import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import 'auth_colors.dart';

/// The Google + Apple social sign-in options, side by side — shared by the
/// Login and Sign-Up screens.
class SocialButtonsRow extends StatelessWidget {
  const SocialButtonsRow({super.key, required this.onGoogle, required this.onApple});

  final VoidCallback onGoogle;
  final VoidCallback onApple;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        Expanded(
          child: SocialButton(
            iconAsset: AppIcons.google,
            label: l10n.t('auth_continue_with_google'),
            onPressed: onGoogle,
          ),
        ),
        const SizedBox(width: AppSpacing.space12),
        Expanded(
          child: SocialButton(
            iconAsset: AppIcons.apple,
            label: l10n.t('auth_continue_with_apple'),
            onPressed: onApple,
          ),
        ),
      ],
    );
  }
}

/// A bordered white "Continue with …" button carrying a brand logo, used for
/// the Google / Apple social sign-in options. Two sit side by side in a row.
class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.iconAsset,
    required this.label,
    required this.onPressed,
  });

  final String iconAsset;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return Material(
      color: Colors.white,
      borderRadius: AppRadius.circular16,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Ink(
          height: 54,
          decoration: BoxDecoration(
            borderRadius: AppRadius.circular16,
            border: Border.all(color: AuthColors.fieldBorder),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(iconAsset, size: 18),
              const SizedBox(width: AppSpacing.space8),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: typography.bodyB5Bold.copyWith(color: AppColors.textPrimary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
