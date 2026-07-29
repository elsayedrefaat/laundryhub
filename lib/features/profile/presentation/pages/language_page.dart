import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/locale_cubit.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/radius/app_radius.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import '../../domain/entities/profile_data.dart';
import '../cubit/profile_cubit.dart';

/// The app's selectable languages, mapped to their locale code. English and
/// Arabic are fully localized (Arabic also switches the app to RTL + the Cairo
/// type scale via [LocaleCubit]); French is a display label only, pending its
/// translations (see docs/TECH_DEBT.md).
const _languages = {'English': 'en', 'Arabic': 'ar', 'French': 'fr'};

/// Pick the active display language. Reached from the Profile screen's
/// "Language" row.
class LanguagePage extends StatefulWidget {
  const LanguagePage({super.key, required this.profile});

  final ProfileData profile;

  @override
  State<LanguagePage> createState() => _LanguagePageState();
}

class _LanguagePageState extends State<LanguagePage> {
  bool _isSaving = false;

  Future<void> _select(String language) async {
    if (language == widget.profile.language || _isSaving) return;
    setState(() {
      _isSaving = true;
    });
    final localeCubit = context.read<LocaleCubit>();
    final succeeded = await context.read<ProfileCubit>().updateLanguage(language);
    if (!mounted) return;
    setState(() {
      _isSaving = false;
    });
    if (succeeded) {
      // Apply the choice to the running app (RTL + Cairo for Arabic). Codes not
      // yet localized (e.g. French) are ignored by LocaleCubit.
      final code = _languages[language];
      if (code != null) await localeCubit.setLanguage(code);
      if (mounted) context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: AppSpacing.pagePadding + AppSpacing.vertical8,
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const AppIcon(AppIcons.backArrow, size: 20, semanticLabel: 'Back'),
                  ),
                  const SizedBox(width: AppSpacing.space4),
                  Text(
                    'Language',
                    style: typography.bodyB1Bold.copyWith(color: AppColors.textPrimary),
                  ),
                ],
              ),
            ),
            Padding(
              padding: AppSpacing.pagePadding,
              child: Column(
                children: [
                  for (final language in _languages.keys)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.space12),
                      child: _LanguageRow(
                        label: language,
                        isSelected: language == widget.profile.language,
                        onTap: () => _select(language),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageRow extends StatelessWidget {
  const _LanguageRow({required this.label, required this.isSelected, required this.onTap});

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);

    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.circular12,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.circular12,
        child: Container(
          padding: AppSpacing.all16,
          decoration: BoxDecoration(
            borderRadius: AppRadius.circular12,
            border: Border.all(color: AppColors.border, width: 0.2),
          ),
          child: Row(
            children: [
              const AppIcon(AppIcons.profileGlobe, size: 20, color: AppColors.textBlack),
              const SizedBox(width: AppSpacing.space12),
              Expanded(
                child: Text(
                  label,
                  style: typography.bodyB3Bold.copyWith(color: AppColors.textPrimary),
                ),
              ),
              if (isSelected)
                const Icon(Icons.check_circle, color: AppColors.primary, size: 22)
              else
                const SizedBox(width: 22, height: 22),
            ],
          ),
        ),
      ),
    );
  }
}
