import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../radius/app_radius.dart';
import '../spacing/app_spacing.dart';
import '../typography/app_typography.dart';

/// Semantic color tone for a [StatusBadge], decoupled from any one
/// feature's status enum so this stays reusable across order status,
/// payment status, etc.
///
/// [success] is confirmed against Figma (the Home screen's "IN PROGRESS"
/// badge). [error] is confirmed against the Orders History mockup's
/// "Cancelled" pill — a light tint, not solid fill, matching [success]'s
/// pale-background-plus-saturated-text pattern. [warning]/[info] remain
/// anticipated from the existing [AppColors] status tokens — verify
/// against Figma when a screen first needs them.
enum AppStatusTone { success, warning, error, info }

/// A small pill-shaped status label, e.g. "IN PROGRESS".
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.label, required this.tone});

  final String label;
  final AppStatusTone tone;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = switch (tone) {
      AppStatusTone.success => (AppColors.successSubtle, AppColors.successStrong),
      AppStatusTone.warning => (AppColors.warning, AppColors.textInverse),
      AppStatusTone.error => (AppColors.errorSubtle, AppColors.error),
      AppStatusTone.info => (AppColors.surfaceSelected, AppColors.primary),
    };

    return Container(
      padding: AppSpacing.horizontal8 + AppSpacing.vertical4,
      decoration: BoxDecoration(color: background, borderRadius: AppRadius.circularFull),
      child: Text(
        label,
        // Figma's badge text is 10px — smaller than the smallest step
        // (bodyB5, 12px) in the type scale. Derived from bodyB5Bold rather
        // than a fresh TextStyle so family/weight/line-height still trace
        // back to the design system; only the one differing dimension is
        // overridden.
        style: AppTypography.of(context).bodyB5Bold.copyWith(fontSize: 10, color: foreground),
      ),
    );
  }
}
