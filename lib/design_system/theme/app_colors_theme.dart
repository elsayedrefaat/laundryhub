import 'package:flutter/material.dart';

import '../colors/app_colors.dart';

/// Colors delivered as a [ThemeExtension], so color tokens follow the same
/// theme-based delivery mechanism as [AppTypography] and the app is ready for
/// a dark theme (add [AppColorsTheme.dark] and a second [ThemeData]).
///
/// This is **additive and backward compatible**: the static [AppColors] tokens
/// remain the single source of truth for the *values* and every existing
/// `AppColors.x` reference keeps working. New/refactored widgets can instead
/// read `Theme.of(context).extension<AppColorsTheme>()!` (or the
/// [BuildContextColors.colors] shortcut) so they automatically adapt when a
/// dark variant is introduced.
@immutable
class AppColorsTheme extends ThemeExtension<AppColorsTheme> {
  const AppColorsTheme({
    required this.primary,
    required this.primaryLight,
    required this.link,
    required this.gradientBlueStart,
    required this.gradientBlueEnd,
    required this.textPrimary,
    required this.textSecondary,
    required this.textInverse,
    required this.background,
    required this.surface,
    required this.surfaceSelected,
    required this.border,
    required this.divider,
    required this.success,
    required this.successStrong,
    required this.successSubtle,
    required this.warning,
    required this.warningSubtle,
    required this.error,
    required this.errorSubtle,
  });

  final Color primary;
  final Color primaryLight;
  final Color link;
  final Color gradientBlueStart;
  final Color gradientBlueEnd;
  final Color textPrimary;
  final Color textSecondary;
  final Color textInverse;
  final Color background;
  final Color surface;
  final Color surfaceSelected;
  final Color border;
  final Color divider;
  final Color success;
  final Color successStrong;
  final Color successSubtle;
  final Color warning;
  final Color warningSubtle;
  final Color error;
  final Color errorSubtle;

  /// The current (light) palette, sourced from the [AppColors] tokens.
  factory AppColorsTheme.light() => const AppColorsTheme(
    primary: AppColors.primary,
    primaryLight: AppColors.primaryLight,
    link: AppColors.link,
    gradientBlueStart: AppColors.gradientBlueStart,
    gradientBlueEnd: AppColors.gradientBlueEnd,
    textPrimary: AppColors.textPrimary,
    textSecondary: AppColors.textSecondary,
    textInverse: AppColors.textInverse,
    background: AppColors.background,
    surface: AppColors.surface,
    surfaceSelected: AppColors.surfaceSelected,
    border: AppColors.border,
    divider: AppColors.divider,
    success: AppColors.success,
    successStrong: AppColors.successStrong,
    successSubtle: AppColors.successSubtle,
    warning: AppColors.warning,
    warningSubtle: AppColors.warningSubtle,
    error: AppColors.error,
    errorSubtle: AppColors.errorSubtle,
  );

  @override
  AppColorsTheme copyWith({
    Color? primary,
    Color? primaryLight,
    Color? link,
    Color? gradientBlueStart,
    Color? gradientBlueEnd,
    Color? textPrimary,
    Color? textSecondary,
    Color? textInverse,
    Color? background,
    Color? surface,
    Color? surfaceSelected,
    Color? border,
    Color? divider,
    Color? success,
    Color? successStrong,
    Color? successSubtle,
    Color? warning,
    Color? warningSubtle,
    Color? error,
    Color? errorSubtle,
  }) {
    return AppColorsTheme(
      primary: primary ?? this.primary,
      primaryLight: primaryLight ?? this.primaryLight,
      link: link ?? this.link,
      gradientBlueStart: gradientBlueStart ?? this.gradientBlueStart,
      gradientBlueEnd: gradientBlueEnd ?? this.gradientBlueEnd,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textInverse: textInverse ?? this.textInverse,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceSelected: surfaceSelected ?? this.surfaceSelected,
      border: border ?? this.border,
      divider: divider ?? this.divider,
      success: success ?? this.success,
      successStrong: successStrong ?? this.successStrong,
      successSubtle: successSubtle ?? this.successSubtle,
      warning: warning ?? this.warning,
      warningSubtle: warningSubtle ?? this.warningSubtle,
      error: error ?? this.error,
      errorSubtle: errorSubtle ?? this.errorSubtle,
    );
  }

  @override
  AppColorsTheme lerp(ThemeExtension<AppColorsTheme>? other, double t) {
    if (other is! AppColorsTheme) return this;
    return AppColorsTheme(
      primary: Color.lerp(primary, other.primary, t)!,
      primaryLight: Color.lerp(primaryLight, other.primaryLight, t)!,
      link: Color.lerp(link, other.link, t)!,
      gradientBlueStart: Color.lerp(gradientBlueStart, other.gradientBlueStart, t)!,
      gradientBlueEnd: Color.lerp(gradientBlueEnd, other.gradientBlueEnd, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textInverse: Color.lerp(textInverse, other.textInverse, t)!,
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceSelected: Color.lerp(surfaceSelected, other.surfaceSelected, t)!,
      border: Color.lerp(border, other.border, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      success: Color.lerp(success, other.success, t)!,
      successStrong: Color.lerp(successStrong, other.successStrong, t)!,
      successSubtle: Color.lerp(successSubtle, other.successSubtle, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningSubtle: Color.lerp(warningSubtle, other.warningSubtle, t)!,
      error: Color.lerp(error, other.error, t)!,
      errorSubtle: Color.lerp(errorSubtle, other.errorSubtle, t)!,
    );
  }
}

/// Ergonomic accessor: `context.colors.primary`.
extension BuildContextColors on BuildContext {
  AppColorsTheme get colors => Theme.of(this).extension<AppColorsTheme>()!;
}
