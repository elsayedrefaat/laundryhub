import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../radius/app_radius.dart';
import '../shadows/app_shadows.dart';
import '../spacing/app_spacing.dart';

/// The app's standard card surface — [AppColors.surface] fill, a hairline
/// border, [AppRadius.circular16], and [AppShadows.card] — used for the
/// Home screen's location, active-order, and quick-reorder cards.
///
/// Pass [onTap] to make the whole card tappable; omit it for a purely
/// informational card.
///
/// [fullWidth] defaults to `true` (the common case — a card stacked in a
/// vertical column). Set it to `false` for a card sized to its content,
/// e.g. an item inside a horizontally-scrolling list, where an unbounded
/// width from the parent would otherwise force a layout error.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.fullWidth = true,
    this.borderWidth = 1,
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool fullWidth;

  /// Figma specifies a 0.2px hairline on every card, but that width doesn't
  /// reliably rasterize as a visible line at typical device pixel ratios —
  /// it reads as no border at all. Defaulting to a solid 1px reproduces
  /// what the design actually shows on screen.
  final double borderWidth;

  /// Defaults to [AppColors.surface] — override for a state-driven surface
  /// tint, e.g. an unread notification card.
  final Color? color;

  /// Defaults to [AppColors.border] — override alongside [color] for a
  /// state-driven card (e.g. a primary-colored border on an unread item).
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final decoration = BoxDecoration(
      color: color ?? AppColors.surface,
      borderRadius: AppRadius.circular16,
      border: Border.all(color: borderColor ?? AppColors.border, width: borderWidth),
      boxShadow: AppShadows.card,
    );
    final content = Padding(padding: padding ?? AppSpacing.all16, child: child);
    final width = fullWidth ? double.infinity : null;

    if (onTap == null) {
      return Container(width: width, decoration: decoration, child: content);
    }

    return Material(
      color: Colors.transparent,
      child: Ink(
        width: width,
        decoration: decoration,
        child: InkWell(onTap: onTap, borderRadius: AppRadius.circular16, child: content),
      ),
    );
  }
}
