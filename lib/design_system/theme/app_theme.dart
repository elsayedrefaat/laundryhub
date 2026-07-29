import 'package:flutter/material.dart';

import '../colors/app_colors.dart';
import '../typography/app_typography.dart';
import 'app_colors_theme.dart';

/// Central [ThemeData] builder. Keeps all theme wiring (color scheme, scaffold
/// background, and the [AppTypography] + [AppColorsTheme] extensions) in one
/// place instead of inline in `main.dart`, and makes the type scale
/// locale-aware so Arabic (Cairo) renders correctly under RTL.
abstract final class AppTheme {
  /// The light theme. Pass [locale] so the bundled type scale resolves to the
  /// right font family (Cairo for `ar`, Nunito otherwise) via
  /// [AppTypography.forLocale].
  static ThemeData light({Locale? locale}) {
    final typography = locale == null ? AppTypography.english() : AppTypography.forLocale(locale);
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
      scaffoldBackgroundColor: AppColors.background,
      extensions: <ThemeExtension<dynamic>>[typography, AppColorsTheme.light()],
    );
  }
}
