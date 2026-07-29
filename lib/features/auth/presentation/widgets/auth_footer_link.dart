import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/typography/app_typography.dart';
import 'auth_colors.dart';

/// The centered "prompt + action" line at the bottom of an auth screen, e.g.
/// "Don't have an account? Sign Up" — [prompt] in muted text, [action] as a
/// tappable royal-blue link.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  final String prompt;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return Text.rich(
      TextSpan(
        style: typography.bodyB4Regular.copyWith(color: AppColors.textSecondary),
        children: [
          TextSpan(text: '$prompt '),
          TextSpan(
            text: action,
            style: typography.bodyB4Bold.copyWith(color: AuthColors.accent),
            recognizer: TapGestureRecognizer()..onTap = onTap,
          ),
        ],
      ),
      textAlign: TextAlign.center,
    );
  }
}
