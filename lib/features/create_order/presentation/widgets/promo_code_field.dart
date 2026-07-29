import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_button.dart';
import '../cubit/create_order_state.dart';

/// The Review step's promo-code entry, covering all three states Figma
/// designs: idle/empty, applied (success), and invalid (error message).
class PromoCodeField extends StatefulWidget {
  const PromoCodeField({
    super.key,
    required this.status,
    required this.errorMessage,
    required this.onApply,
  });

  final PromoStatus status;
  final String? errorMessage;
  final ValueChanged<String> onApply;

  @override
  State<PromoCodeField> createState() => _PromoCodeFieldState();
}

class _PromoCodeFieldState extends State<PromoCodeField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final isInvalid = widget.status == PromoStatus.invalid;
    final isApplied = widget.status == PromoStatus.applied;
    final isChecking = widget.status == PromoStatus.checking;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Have a promo code?',
          style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.space8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _controller,
                enabled: !isApplied,
                textCapitalization: TextCapitalization.characters,
                style: typography.bodyB3Regular.copyWith(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Enter code',
                  hintStyle: typography.bodyB3Regular.copyWith(color: AppColors.textSecondary),
                  filled: true,
                  fillColor: isApplied ? AppColors.successSubtle : AppColors.surface,
                  contentPadding: AppSpacing.horizontal16 + AppSpacing.vertical12,
                  border: OutlineInputBorder(
                    borderRadius: AppRadius.circular12,
                    borderSide: BorderSide(
                      color: isInvalid ? AppColors.error : AppColors.border,
                      width: isInvalid ? 1 : 0.2,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: AppRadius.circular12,
                    borderSide: BorderSide(
                      color: isInvalid ? AppColors.error : AppColors.border,
                      width: isInvalid ? 1 : 0.2,
                    ),
                  ),
                  suffixIcon: isApplied
                      ? const Icon(Icons.check_circle, color: AppColors.successStrong)
                      : null,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.space8),
            ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: AppButton(
                label: isChecking ? '...' : (isApplied ? 'Applied' : 'Apply'),
                onPressed: isApplied || isChecking
                    ? null
                    : () {
                        if (_controller.text.trim().isNotEmpty) widget.onApply(_controller.text);
                      },
              ),
            ),
          ],
        ),
        if (isInvalid && widget.errorMessage != null) ...[
          const SizedBox(height: AppSpacing.space4),
          Text(
            widget.errorMessage!,
            style: typography.bodyB5Regular.copyWith(color: AppColors.error),
          ),
        ],
      ],
    );
  }
}
