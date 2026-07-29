import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';

/// The Profile screen's hero section: a gradient banner containing the
/// screen title, avatar, and user name.
///
/// Figma has no photo asset to source a real avatar from (see
/// `docs/design-system/icons.md`) — the placeholder person icon already
/// established for the bottom nav's "no photo" state is reused here inside
/// a circular frame, rather than inventing a new avatar treatment.
///
/// No back button: Profile is a root bottom-nav destination, not a screen
/// pushed onto a stack, so there's nowhere for "back" to meaningfully go.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({super.key, required this.name});

  final String name;

  /// A solid top-to-bottom blend from [AppColors.primary] to the shared
  /// brand light-blue stop — not a fade to transparent, so the header reads
  /// as one solid banner with a crisp edge where it meets the page content
  /// below, instead of melting into the white background.
  static const _gradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.primary, AppColors.gradientBlueStart],
  );

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.paddingOf(context).top + 12,
        bottom: AppSpacing.space20,
      ),
      decoration: const BoxDecoration(gradient: _gradient),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: AppSpacing.pagePadding,
            child: Text(
              'Profile',
              style: typography.bodyB2Bold.copyWith(color: AppColors.textInverse),
            ),
          ),
          const SizedBox(height: AppSpacing.space20),
          Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: AppColors.textInverse, shape: BoxShape.circle),
            child: const CircleAvatar(
              backgroundColor: AppColors.surfaceTint,
              child: AppIcon(AppIcons.navProfilePlaceholder, size: 36, color: AppColors.primary),
            ),
          ),
          const SizedBox(height: AppSpacing.space8),
          Text(name, style: typography.bodyB1Bold.copyWith(color: AppColors.textInverse)),
        ],
      ),
    );
  }
}
