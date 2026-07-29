import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../radius/app_radius.dart';
import '../spacing/app_spacing.dart';
import '../typography/app_typography.dart';

/// Visual treatment for [AppButton]. Extend this as new Figma button
/// variants are actually needed by a screen — see the Button component
/// sheet in Figma for the full theme/type/size/state matrix this
/// intentionally does not build upfront.
enum AppButtonVariant {
  /// Filled with [AppColors.primary], white label — the primary CTA.
  solid,

  /// Light background tint, [AppColors.primary] label — a lower-emphasis
  /// action placed on top of a colored surface (e.g. the Home promo banner).
  tinted,

  /// White/surface background, bordered, [AppColors.textPrimary] label —
  /// a secondary CTA paired with a [solid] primary one (e.g. "Back To
  /// home" beneath the Order Confirmation dialog's "Track Your Order").
  outline,

  /// White/surface background, [AppColors.primary]-bordered,
  /// [AppColors.primary] label — a standalone bordered action, distinct
  /// from [outline] (e.g. the Saved Addresses screen's "Add New Address").
  outlinePrimary,
}

/// A tappable button built from design tokens only.
///
/// Only the variants actually used so far are implemented — see
/// [AppButtonVariant]. [tinted] renders visually small (matching Figma), so
/// its tap target is expanded to the 48×48dp accessibility minimum without
/// changing its visible size.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.solid,
    this.icon,
    this.trailingIcon,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final Widget? icon;

  /// An icon placed after the label instead of before it (e.g. the Select
  /// Service screen's "Select Bag" CTA).
  final Widget? trailingIcon;

  /// Whether the button fills its parent's width (e.g. the full-width
  /// "Schedule Pickup" CTA) rather than sizing to its content.
  final bool expand;

  static const double _minTapTarget = 48;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final isSolid = variant == AppButtonVariant.solid;
    final isOutline =
        variant == AppButtonVariant.outline || variant == AppButtonVariant.outlinePrimary;
    final isTinted = variant == AppButtonVariant.tinted;
    final borderRadius = isTinted ? AppRadius.circular8 : AppRadius.circular12;
    final labelColor = switch (variant) {
      AppButtonVariant.solid => AppColors.textInverse,
      AppButtonVariant.tinted => AppColors.primary,
      AppButtonVariant.outline => AppColors.textPrimary,
      AppButtonVariant.outlinePrimary => AppColors.primary,
    };
    final borderColor = variant == AppButtonVariant.outlinePrimary
        ? AppColors.primary
        : AppColors.border;
    final labelStyle = isSolid || isOutline ? typography.bodyB2Regular : typography.bodyB4Regular;

    final content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[icon!, const SizedBox(width: AppSpacing.space8)],
        Text(label, style: labelStyle.copyWith(color: labelColor)),
        if (trailingIcon != null) ...[const SizedBox(width: AppSpacing.space8), trailingIcon!],
      ],
    );

    Widget button = Material(
      color: Colors.transparent,
      child: Ink(
        width: expand ? double.infinity : null,
        decoration: BoxDecoration(
          color: isSolid
              ? AppColors.primary
              : (isOutline ? AppColors.surface : AppColors.surfaceTint),
          borderRadius: borderRadius,
          border: isOutline ? Border.all(color: borderColor, width: 1) : null,
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: borderRadius,
          child: Padding(
            padding: isSolid || isOutline ? AppSpacing.all16 : AppSpacing.all8,
            child: content,
          ),
        ),
      ),
    );

    // A disabled button stays the same shape/color, just muted — matches
    // the "Save Address" button's disabled state in the Add Address mockup,
    // and applies uniformly to every AppButton rather than only this screen.
    if (onPressed == null) {
      button = Opacity(opacity: 0.5, child: button);
    }

    // The tinted variant renders below the 48dp accessibility minimum at
    // its designed visual size — expand the tap target invisibly rather
    // than changing what's on screen. `widthFactor`/`heightFactor: 1` are
    // load-bearing here: a bare `Center` expands to fill whatever loose
    // constraints it's given (e.g. a whole-row width inside a Column),
    // which visually re-centers the button in its parent instead of just
    // padding out to the 48dp floor — exactly the "changing what's on
    // screen" this comment says not to do.
    if (isTinted) {
      button = ConstrainedBox(
        constraints: const BoxConstraints(minWidth: _minTapTarget, minHeight: _minTapTarget),
        child: Center(widthFactor: 1, heightFactor: 1, child: button),
      );
    }

    return button;
  }
}
