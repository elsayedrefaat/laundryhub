import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';

/// A centered label flanked by hairline rules — the "or" separator between
/// the primary CTA and the social sign-in buttons.
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, this.label = 'or'});

  final String label;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return Row(
      children: [
        const Expanded(child: Divider(color: AppColors.borderSubtle, thickness: 1)),
        Padding(
          padding: AppSpacing.horizontal12,
          child: Text(
            label,
            style: typography.bodyB4Regular.copyWith(color: AppColors.textSecondary),
          ),
        ),
        const Expanded(child: Divider(color: AppColors.borderSubtle, thickness: 1)),
      ],
    );
  }
}
