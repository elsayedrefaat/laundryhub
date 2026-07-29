import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/typography/app_typography.dart';
import 'auth_colors.dart';

/// The full-width royal-blue pill CTA used by the auth screens ("Log In" /
/// "Create Account"). Distinct from the app's rounded [AppButton] — the auth
/// design calls for a fully-rounded stadium shape.
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;

  /// Swaps the label for a spinner while a real network request (sign-in
  /// or sign-up) is in flight, rather than just disabling the button with
  /// no visible feedback.
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return Material(
      color: AuthColors.accent,
      borderRadius: AppRadius.circularFull,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: isLoading ? null : onPressed,
        child: SizedBox(
          height: 56,
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.textInverse,
                    ),
                  )
                : Text(label, style: typography.bodyB2Bold.copyWith(color: AppColors.textInverse)),
          ),
        ),
      ),
    );
  }
}
