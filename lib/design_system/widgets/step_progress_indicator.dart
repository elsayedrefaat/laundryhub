import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../spacing/app_spacing.dart';
import '../typography/app_typography.dart';

/// The 4-step progress indicator shown across the whole Create Order flow
/// (Service → Bag & Items → Schedule → Review).
///
/// Simplified from Figma by one detail: the active step's circle has a
/// faint decorative halo ring behind it there; omitted here as a minor,
/// non-structural visual approximation.
class StepProgressIndicator extends StatelessWidget {
  const StepProgressIndicator({super.key, required this.currentStep});

  /// 1-based index of the active step (1 = Service, 4 = Review).
  final int currentStep;

  static const _labels = ['SERVICE', 'BAG & ITEMS', 'SCHEDULE', 'REVIEW'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _labels.length; i++) ...[
          if (i > 0) const Expanded(child: _StepConnector()),
          _Step(index: i + 1, label: _labels[i], currentStep: currentStep),
        ],
      ],
    );
  }
}

class _StepConnector extends StatelessWidget {
  const _StepConnector();

  @override
  Widget build(BuildContext context) => Container(height: 1, color: AppColors.primaryLight);
}

class _Step extends StatelessWidget {
  const _Step({required this.index, required this.label, required this.currentStep});

  final int index;
  final String label;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final isCompleted = index < currentStep;
    final isActive = index == currentStep;
    final isPending = index > currentStep;

    final circle = Container(
      width: 36,
      height: 36,
      padding: AppSpacing.all4 + const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: isPending ? AppColors.tap : AppColors.surface,
        shape: BoxShape.circle,
        border: Border.all(
          color: isPending ? AppColors.textSecondary : AppColors.primary,
          width: isPending ? 0.5 : 1,
        ),
      ),
      child: Center(
        child: Text(
          '$index',
          style: AppTypography.of(
            context,
          ).bodyB5Bold.copyWith(color: isPending ? AppColors.textSecondary : AppColors.textPrimary),
        ),
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        isCompleted
            ? Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle),
                child: const Center(
                  child: Icon(Icons.check, color: AppColors.textInverse, size: 18),
                ),
              )
            : circle,
        const SizedBox(height: AppSpacing.space4),
        Text(
          label,
          style: AppTypography.of(context).bodyB5Bold.copyWith(
            color: isPending
                ? AppColors.textSecondary
                : (isActive ? AppColors.primary : AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
