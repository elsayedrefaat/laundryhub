import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../spacing/app_spacing.dart';
import '../typography/app_typography.dart';

/// An inline "nothing here yet" message, e.g. for a section with no data.
///
/// No screen in the Figma file designs an empty state, so this uses a
/// built-in Material icon (per the Icon Policy's fallback rule) rather
/// than a Figma asset.
///
/// Plain icon + [message] by default, for a small inline section. Set
/// [title] when the empty state is a whole screen's content instead — it
/// switches to a larger icon badge, a bold headline, and (via [action]) an
/// optional button below the message, e.g. the Pickup Location sheet's
/// "Add New Address" CTA.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.title,
    this.action,
  });

  final String message;
  final IconData icon;
  final String? title;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final title = this.title;

    return Padding(
      padding: AppSpacing.all16,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.iconBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: AppColors.primary, size: 36),
            )
          else
            Icon(icon, color: AppColors.textSecondary, size: 32),
          const SizedBox(height: AppSpacing.space12),
          if (title != null) ...[
            Text(
              title,
              textAlign: TextAlign.center,
              style: typography.bodyB2Bold.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.space8),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: typography.bodyB4Regular.copyWith(color: AppColors.textSecondary),
          ),
          if (action != null) ...[const SizedBox(height: AppSpacing.space16), action!],
        ],
      ),
    );
  }
}
