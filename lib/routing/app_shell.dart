import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../design_system/colors/app_colors.dart';
import '../design_system/spacing/app_spacing.dart';
import '../design_system/widgets/bottom_nav_bar.dart';

/// Hosts the three tab-root screens (Home, Orders, Profile) behind a single
/// [BottomNavBar] instance.
///
/// Before this shell existed, each of the three screens rendered its own
/// copy of [BottomNavBar] inside its own [Positioned]. Every tab switch was
/// then a full route change — go_router tore down the old screen (and its
/// nav bar) and animated in the new one (and *its* nav bar), which visibly
/// shifted the nav bar mid-transition even though both copies used the same
/// `bottom: 40`. Routing the three tabs through a
/// [StatefulShellRoute.indexedStack] instead keeps this single nav bar
/// mounted at a fixed position for the shell's lifetime — only the branch
/// content underneath it swaps, via [IndexedStack], with no transition
/// animation to desync.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Stack(
          children: [
            navigationShell,
            Positioned(
              left: AppSpacing.space16,
              right: AppSpacing.space16,
              bottom: 40,
              child: BottomNavBar(
                currentTab: AppNavTab.values[navigationShell.currentIndex],
                onTabSelected: (tab) => navigationShell.goBranch(AppNavTab.values.indexOf(tab)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
