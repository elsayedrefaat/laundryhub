import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../../../design_system/widgets/app_card.dart';
import '../../../../design_system/widgets/empty_state.dart';
import '../../domain/entities/quick_reorder_item.dart';

/// The Home screen's "Quick Reorder" section — a horizontally scrollable
/// list of past orders, or an empty state when there's no history.
class QuickReorderSection extends StatelessWidget {
  const QuickReorderSection({super.key, required this.items, required this.onItemTap});

  final List<QuickReorderItem> items;
  final ValueChanged<QuickReorderItem> onItemTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Quick Reorder',
          style: AppTypography.of(context).bodyB1Bold.copyWith(color: AppColors.textPrimary),
        ),
        const SizedBox(height: AppSpacing.space12),
        if (items.isEmpty)
          const EmptyState(message: 'No past orders yet — your reorder history will show up here.')
        else
          SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.space12),
              itemBuilder: (context, index) {
                final item = items[index];
                return _QuickReorderCard(item: item, onTap: () => onItemTap(item));
              },
            ),
          ),
      ],
    );
  }
}

class _QuickReorderCard extends StatelessWidget {
  const _QuickReorderCard({required this.item, required this.onTap});

  final QuickReorderItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    final iconAsset = switch (item.iconType) {
      ServiceIconType.washAndIron => AppIcons.washAndIron,
      ServiceIconType.ironOnly => AppIcons.ironOnly,
      ServiceIconType.laundryMachine => AppIcons.laundryMachine,
    };

    return AppCard(
      onTap: onTap,
      fullWidth: false,
      // Figma's card is a fixed 93px tall with its 71px icon vertically
      // centered — an 11px top/bottom pad (off the 4pt scale) reproduces
      // that, rather than the icon's own height determining the card height.
      padding: AppSpacing.horizontal12 + const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 71,
            height: 71,
            decoration: const BoxDecoration(
              color: AppColors.iconBackground,
              borderRadius: AppRadius.circular16,
            ),
            child: Center(child: AppIcon(iconAsset, size: 40)),
          ),
          const SizedBox(width: AppSpacing.space8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(item.title, style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary)),
              const SizedBox(height: AppSpacing.space4),
              Text(
                item.subtitle,
                style: typography.bodyB5Medium.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.space4),
              Text(
                '\$${item.price.toStringAsFixed(0)}',
                style: typography.bodyB3Bold.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
