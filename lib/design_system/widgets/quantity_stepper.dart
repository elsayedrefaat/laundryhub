import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../radius/app_radius.dart';
import '../spacing/app_spacing.dart';
import '../typography/app_typography.dart';

/// A pill-shaped quantity counter with decrement/increment buttons.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    super.key,
    required this.quantity,
    required this.onChanged,
    this.min = 0,
    this.max = 99,
  });

  final int quantity;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;

  @override
  Widget build(BuildContext context) {
    final canDecrement = quantity > min;
    final canIncrement = quantity < max;

    return Container(
      padding: AppSpacing.all4,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.circularFull,
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(
            icon: Icons.remove,
            onTap: canDecrement ? () => onChanged(quantity - 1) : null,
          ),
          SizedBox(
            width: 28,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: AppTypography.of(context).bodyB3Bold.copyWith(color: AppColors.textPrimary),
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            isPrimary: true,
            onTap: canIncrement ? () => onChanged(quantity + 1) : null,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({required this.icon, required this.onTap, this.isPrimary = false});

  final IconData icon;
  final VoidCallback? onTap;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null;
    final background = isPrimary && isEnabled ? AppColors.primary : AppColors.toggleMinus;
    final iconColor = isPrimary && isEnabled ? AppColors.textInverse : AppColors.textPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: iconColor),
        ),
      ),
    );
  }
}
