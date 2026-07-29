import 'package:flutter/material.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_button.dart';

/// Shown after a successful "Confirm" on the Review step — a success
/// checkmark, headline/subtitle, and two actions: track the new order, or
/// return to Home.
///
/// Figma's copy reads "Order Placed Seccefuly" — corrected here to
/// "Successfully" as an obvious source typo, not a deliberate wording
/// choice (per the Design Gap Policy: fix clear content errors rather than
/// ship them verbatim).
class OrderConfirmationDialog extends StatelessWidget {
  const OrderConfirmationDialog({
    super.key,
    required this.onTrackOrder,
    required this.onBackToHome,
  });

  final VoidCallback onTrackOrder;
  final VoidCallback onBackToHome;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final l10n = context.l10n;

    return Dialog(
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: AppRadius.circular12,
        side: BorderSide(color: AppColors.border),
      ),
      child: Padding(
        padding: AppSpacing.all20 + AppSpacing.vertical12,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppIcon(AppIcons.orderConfirmed, width: 119, height: 117),
            const SizedBox(height: AppSpacing.space20),
            Text(
              l10n.t('order_confirmation_title'),
              textAlign: TextAlign.center,
              // Figma specifies Inter SemiBold at 20px; the app's type
              // scale has no bundled SemiBold at that size, so this uses
              // bodyB1Bold (20px Bold, Nunito) as the closest existing
              // token rather than introducing a one-off font/weight.
              style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.space8),
            Text(
              l10n.t('order_confirmation_subtitle'),
              textAlign: TextAlign.center,
              style: typography.bodyB4Regular.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.space20),
            AppButton(
              label: l10n.t('order_confirmation_track'),
              expand: true,
              onPressed: onTrackOrder,
            ),
            const SizedBox(height: AppSpacing.space12),
            AppButton(
              label: l10n.t('order_confirmation_back_home'),
              expand: true,
              variant: AppButtonVariant.outline,
              onPressed: onBackToHome,
            ),
          ],
        ),
      ),
    );
  }
}
