import 'package:flutter/material.dart';

import '../../core/localization/app_localizations.dart';
import '../colors/app_colors.dart';
import '../spacing/app_spacing.dart';
import '../typography/app_typography.dart';
import 'app_button.dart';

/// A centered error message with an optional retry action.
///
/// No screen in the Figma file designs an error state — the current visual
/// (pink icon circle, bold title, gray body copy, "Try Again" button with
/// a leading refresh icon) is sourced from a plain reference mockup titled
/// "Connection Error", not a Figma frame — so the icon is a built-in
/// Material glyph (per the Icon Policy's fallback rule) rather than an
/// exported asset.
class ErrorState extends StatelessWidget {
  const ErrorState({super.key, this.title, required this.message, this.onRetry});

  /// Defaults to the mockup's generic, localized heading — callers only need
  /// to override this if a specific failure warrants a more precise title.
  final String? title;

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final l10n = context.l10n;

    return Center(
      child: Padding(
        padding: AppSpacing.all16,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(color: AppColors.errorSubtle, shape: BoxShape.circle),
              child: const Icon(Icons.info_outline, color: AppColors.error, size: 32),
            ),
            const SizedBox(height: AppSpacing.space16),
            Text(
              title ?? l10n.t('error_state_title'),
              style: typography.bodyB2Bold.copyWith(color: AppColors.textPrimary),
            ),
            const SizedBox(height: AppSpacing.space8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: typography.bodyB4Regular.copyWith(color: AppColors.textSecondary),
            ),
            if (onRetry case final onRetry?) ...[
              const SizedBox(height: AppSpacing.space20),
              AppButton(
                label: l10n.t('error_state_try_again'),
                icon: const Icon(Icons.refresh, color: AppColors.textInverse, size: 20),
                onPressed: onRetry,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
