import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../icons/app_icons.dart';
import '../radius/app_radius.dart';
import '../spacing/app_spacing.dart';
import '../typography/app_typography.dart';

/// The three root destinations reachable from [BottomNavBar].
enum AppNavTab { home, orders, profile }

/// The app's floating pill-shaped bottom navigation bar.
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key, required this.currentTab, required this.onTabSelected});

  final AppNavTab currentTab;
  final ValueChanged<AppNavTab> onTabSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      // No explicit height: Figma specifies 72, but forcing that exact
      // value double-constrains against the nested item padding below and
      // overflows by a sub-pixel amount depending on font-metric rounding.
      // Letting the bar hug its padded content lands within ~1px of 72
      // without the fragile exact-height fight.
      padding: AppSpacing.horizontal20 + AppSpacing.vertical8,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.circularFull,
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: _NavItem(
              label: 'Home',
              asset: AppIcons.navHome,
              isActive: currentTab == AppNavTab.home,
              onTap: () => onTabSelected(AppNavTab.home),
            ),
          ),
          Expanded(
            child: _NavItem(
              label: 'Orders',
              asset: AppIcons.navOrders,
              isActive: currentTab == AppNavTab.orders,
              onTap: () => onTabSelected(AppNavTab.orders),
            ),
          ),
          Expanded(
            child: _NavItem(
              label: 'Profile',
              asset: AppIcons.navProfilePlaceholder,
              isActive: currentTab == AppNavTab.profile,
              onTap: () => onTabSelected(AppNavTab.profile),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.asset,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final String asset;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isActive ? AppColors.textInverse : AppColors.textPrimary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.circularFull,
        child: Container(
          width: double.infinity,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          // Figma's nav-item padding is a literal 10px horizontal — off
          // the standard spacing scale, so not built from an AppSpacing
          // constant.
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: AppSpacing.space4),
          decoration: BoxDecoration(
            color: isActive ? AppColors.primary : null,
            borderRadius: AppRadius.circularFull,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(asset, size: 20, color: color),
              const SizedBox(height: AppSpacing.space4),
              Text(label, style: AppTypography.of(context).bodyB3Bold.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }
}
