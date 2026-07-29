import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../spacing/app_spacing.dart';
import '../typography/app_typography.dart';

/// A centered loading indicator, with an optional caption.
class LoadingState extends StatelessWidget {
  const LoadingState({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(color: AppColors.primary),
          if (message case final message?) ...[
            const SizedBox(height: AppSpacing.space16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.of(
                context,
              ).bodyB4Regular.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ],
      ),
    );
  }
}
