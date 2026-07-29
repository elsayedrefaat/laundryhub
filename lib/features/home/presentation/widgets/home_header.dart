import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';

/// The Home screen's greeting header: "Welcome back, {name}" with a waving
/// hand, a subtitle, and the notifications bell.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, required this.userName, required this.onNotificationTap});

  final String userName;
  final VoidCallback onNotificationTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      'Welcome back, $userName',
                      style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
                    ),
                  ),
                  // Figma's literal 10px gap here — off the 4pt scale, so
                  // not built from an AppSpacing token.
                  const SizedBox(width: 10),
                  const AppIcon(AppIcons.wavingHand, size: 24),
                ],
              ),
              const SizedBox(height: AppSpacing.space4),
              Text(
                'Ready to freshen up your clothes today?',
                // Figma applies the Cairo (Arabic) font family to this
                // English sentence — almost certainly a leftover from
                // testing, not intentional. AppTypography resolves font
                // family by locale, not per-widget, so this correctly
                // renders in Nunito rather than replicating that mismatch.
                style: typography.bodyB3Regular.copyWith(color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onNotificationTap,
          // IconButton's default 48dp tap target padding would inset the
          // icon 12px short of the card edges below it, out of step with
          // Figma's flush-to-edge 24px icon — zeroed out here so the glyph
          // itself aligns while still keeping a real tappable Material button.
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(),
          icon: const AppIcon(AppIcons.notification, size: 24, semanticLabel: 'Notifications'),
        ),
      ],
    );
  }
}
