import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';

enum OrdersTab { active, history }

/// The Orders screen's Active/History segmented control.
class OrdersTabSwitcher extends StatelessWidget {
  const OrdersTabSwitcher({super.key, required this.selected, required this.onChanged});

  final OrdersTab selected;
  final ValueChanged<OrdersTab> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      // Figma's literal padding (6.2px) — off the standard spacing scale.
      padding: const EdgeInsets.all(6.2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circular24,
        border: Border.all(color: AppColors.border, width: 0.2),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TabButton(
              label: 'Active',
              isSelected: selected == OrdersTab.active,
              onTap: () => onChanged(OrdersTab.active),
            ),
          ),
          Expanded(
            child: _TabButton(
              label: 'History',
              isSelected: selected == OrdersTab.history,
              onTap: () => onChanged(OrdersTab.history),
            ),
          ),
        ],
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final style = isSelected
        ? typography.bodyB4Bold.copyWith(color: AppColors.textInverse)
        : typography.bodyB4Regular.copyWith(color: AppColors.textSecondary);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.circular16,
        child: Container(
          padding: AppSpacing.vertical12,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : null,
            borderRadius: AppRadius.circular16,
            // Approximates Figma's colored drop-shadow on the selected tab
            // (a two-layer, blue-tinted shadow) with a single close match
            // rather than adding a one-off shadow token for it.
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : null,
          ),
          child: Center(child: Text(label, style: style)),
        ),
      ),
    );
  }
}
