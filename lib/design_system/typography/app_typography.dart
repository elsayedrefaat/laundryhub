import 'package:flutter/material.dart';

/// A single point size in the type scale: font size, weight, and line
/// height, expressed exactly as extracted from the Figma text style tokens
/// (e.g. `English/Body/B3/: Bold`).
class _TypeSpec {
  const _TypeSpec({required this.fontSize, required this.fontWeight, required this.height});

  final double fontSize;
  final FontWeight fontWeight;

  /// Multiplier of [fontSize], matching Figma's unitless line-height value.
  final double height;
}

// Figma has no dedicated Arabic type scale defined (only a stray, seemingly
// unmaintained "Body/B2" token in a different size). Until the design
// introduces one, the Arabic/Cairo scale intentionally reuses these same
// sizes so the two locales share a consistent rhythm — only the font
// family changes.
const _headingH5 = _TypeSpec(fontSize: 24, fontWeight: FontWeight.w700, height: 1.10);
const _bodyB1Bold = _TypeSpec(fontSize: 20, fontWeight: FontWeight.w700, height: 1.45);
const _bodyB2Regular = _TypeSpec(fontSize: 18, fontWeight: FontWeight.w400, height: 1.45);
const _bodyB2Bold = _TypeSpec(fontSize: 18, fontWeight: FontWeight.w700, height: 1.45);
const _bodyB3Regular = _TypeSpec(fontSize: 16, fontWeight: FontWeight.w400, height: 1.45);
const _bodyB3Medium = _TypeSpec(fontSize: 16, fontWeight: FontWeight.w500, height: 1.45);
const _bodyB3SemiBold = _TypeSpec(fontSize: 16, fontWeight: FontWeight.w600, height: 1.45);
const _bodyB3Bold = _TypeSpec(fontSize: 16, fontWeight: FontWeight.w700, height: 1.45);
const _bodyB4Regular = _TypeSpec(fontSize: 14, fontWeight: FontWeight.w400, height: 1.45);
const _bodyB4Medium = _TypeSpec(fontSize: 14, fontWeight: FontWeight.w500, height: 1.45);
const _bodyB4Bold = _TypeSpec(fontSize: 14, fontWeight: FontWeight.w700, height: 1.45);
const _bodyB5Regular = _TypeSpec(fontSize: 12, fontWeight: FontWeight.w400, height: 1.45);
const _bodyB5Medium = _TypeSpec(fontSize: 12, fontWeight: FontWeight.w500, height: 1.45);
const _bodyB5Bold = _TypeSpec(fontSize: 12, fontWeight: FontWeight.w700, height: 1.45);

/// The bundled variable-font families, declared in `pubspec.yaml` under
/// `assets/fonts/`. Each file covers its full weight (and, for Cairo,
/// slant) range, so [FontWeight] alone selects the right instance — no
/// per-weight asset entries needed.
abstract final class _FontFamily {
  static const english = 'Nunito';
  static const arabic = 'Cairo';
}

/// The app's type scale, mapped 1:1 to the Figma text style tokens
/// (`Heading/H5`, `Body/B1`–`Body/B5`).
///
/// Deliberately holds shape only — font family, weight, size, and line
/// height — and never a [Color]. Color is applied at the point of use (or
/// via component/theme styles), which keeps every style reusable as-is
/// under both a light and a future dark theme.
///
/// Registered on [ThemeData] as a [ThemeExtension], so the active instance
/// can be swapped per app locale (English → Nunito, Arabic → Cairo) without
/// touching call sites — widgets always read through [AppTypography.of].
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.headingH5,
    required this.bodyB1Bold,
    required this.bodyB2Regular,
    required this.bodyB2Bold,
    required this.bodyB3Regular,
    required this.bodyB3Medium,
    required this.bodyB3SemiBold,
    required this.bodyB3Bold,
    required this.bodyB4Regular,
    required this.bodyB4Medium,
    required this.bodyB4Bold,
    required this.bodyB5Regular,
    required this.bodyB5Medium,
    required this.bodyB5Bold,
  });

  /// English (LTR) type scale, set in the bundled Nunito variable font.
  factory AppTypography.english() => AppTypography._fromFontFamily(_FontFamily.english);

  /// Arabic (RTL) type scale, set in the bundled Cairo variable font.
  factory AppTypography.arabic() => AppTypography._fromFontFamily(_FontFamily.arabic);

  /// Resolves the type scale for [locale] — Arabic uses [AppTypography.arabic],
  /// every other language falls back to [AppTypography.english].
  factory AppTypography.forLocale(Locale locale) {
    return locale.languageCode == 'ar' ? AppTypography.arabic() : AppTypography.english();
  }

  factory AppTypography._fromFontFamily(String fontFamily) {
    TextStyle build(_TypeSpec spec) => TextStyle(
      fontFamily: fontFamily,
      fontSize: spec.fontSize,
      fontWeight: spec.fontWeight,
      height: spec.height,
      letterSpacing: 0,
    );
    return AppTypography(
      headingH5: build(_headingH5),
      bodyB1Bold: build(_bodyB1Bold),
      bodyB2Regular: build(_bodyB2Regular),
      bodyB2Bold: build(_bodyB2Bold),
      bodyB3Regular: build(_bodyB3Regular),
      bodyB3Medium: build(_bodyB3Medium),
      bodyB3SemiBold: build(_bodyB3SemiBold),
      bodyB3Bold: build(_bodyB3Bold),
      bodyB4Regular: build(_bodyB4Regular),
      bodyB4Medium: build(_bodyB4Medium),
      bodyB4Bold: build(_bodyB4Bold),
      bodyB5Regular: build(_bodyB5Regular),
      bodyB5Medium: build(_bodyB5Medium),
      bodyB5Bold: build(_bodyB5Bold),
    );
  }

  /// `Heading/H5` — 24pt bold. Section and screen headings.
  final TextStyle headingH5;

  /// `Body/B1: Bold` — 20pt bold. Prominent standalone text (e.g. prices).
  final TextStyle bodyB1Bold;

  /// `Body/B2: Regular` — 18pt regular.
  final TextStyle bodyB2Regular;

  /// `Body/B2: Bold` — 18pt bold.
  final TextStyle bodyB2Bold;

  /// `Body/B3: Regular` — 16pt regular. Default body text.
  final TextStyle bodyB3Regular;

  /// `Body/B3: Medium` — 16pt medium.
  final TextStyle bodyB3Medium;

  /// `Body/B3: SemiBold` — 16pt semi-bold.
  final TextStyle bodyB3SemiBold;

  /// `Body/B3: Bold` — 16pt bold. Button labels, card titles.
  final TextStyle bodyB3Bold;

  /// `Body/B4: Regular` — 14pt regular.
  final TextStyle bodyB4Regular;

  /// `Body/B4: Medium` — 14pt medium.
  final TextStyle bodyB4Medium;

  /// `Body/B4: Bold` — 14pt bold.
  final TextStyle bodyB4Bold;

  /// `Body/B5: Regular` — 12pt regular. Captions, helper text.
  final TextStyle bodyB5Regular;

  /// `Body/B5: Medium` — 12pt medium.
  final TextStyle bodyB5Medium;

  /// `Body/B5: Bold` — 12pt bold.
  final TextStyle bodyB5Bold;

  /// Reads the active [AppTypography] from [context]'s [Theme].
  ///
  /// Falls back to [AppTypography.english] if none is registered yet, so
  /// this remains safe to call before the app theme wires up locale-aware
  /// typography.
  static AppTypography of(BuildContext context) {
    return Theme.of(context).extension<AppTypography>() ?? AppTypography.english();
  }

  @override
  AppTypography copyWith({
    TextStyle? headingH5,
    TextStyle? bodyB1Bold,
    TextStyle? bodyB2Regular,
    TextStyle? bodyB2Bold,
    TextStyle? bodyB3Regular,
    TextStyle? bodyB3Medium,
    TextStyle? bodyB3SemiBold,
    TextStyle? bodyB3Bold,
    TextStyle? bodyB4Regular,
    TextStyle? bodyB4Medium,
    TextStyle? bodyB4Bold,
    TextStyle? bodyB5Regular,
    TextStyle? bodyB5Medium,
    TextStyle? bodyB5Bold,
  }) {
    return AppTypography(
      headingH5: headingH5 ?? this.headingH5,
      bodyB1Bold: bodyB1Bold ?? this.bodyB1Bold,
      bodyB2Regular: bodyB2Regular ?? this.bodyB2Regular,
      bodyB2Bold: bodyB2Bold ?? this.bodyB2Bold,
      bodyB3Regular: bodyB3Regular ?? this.bodyB3Regular,
      bodyB3Medium: bodyB3Medium ?? this.bodyB3Medium,
      bodyB3SemiBold: bodyB3SemiBold ?? this.bodyB3SemiBold,
      bodyB3Bold: bodyB3Bold ?? this.bodyB3Bold,
      bodyB4Regular: bodyB4Regular ?? this.bodyB4Regular,
      bodyB4Medium: bodyB4Medium ?? this.bodyB4Medium,
      bodyB4Bold: bodyB4Bold ?? this.bodyB4Bold,
      bodyB5Regular: bodyB5Regular ?? this.bodyB5Regular,
      bodyB5Medium: bodyB5Medium ?? this.bodyB5Medium,
      bodyB5Bold: bodyB5Bold ?? this.bodyB5Bold,
    );
  }

  @override
  AppTypography lerp(ThemeExtension<AppTypography>? other, double t) {
    if (other is! AppTypography) return this;
    return AppTypography(
      headingH5: TextStyle.lerp(headingH5, other.headingH5, t)!,
      bodyB1Bold: TextStyle.lerp(bodyB1Bold, other.bodyB1Bold, t)!,
      bodyB2Regular: TextStyle.lerp(bodyB2Regular, other.bodyB2Regular, t)!,
      bodyB2Bold: TextStyle.lerp(bodyB2Bold, other.bodyB2Bold, t)!,
      bodyB3Regular: TextStyle.lerp(bodyB3Regular, other.bodyB3Regular, t)!,
      bodyB3Medium: TextStyle.lerp(bodyB3Medium, other.bodyB3Medium, t)!,
      bodyB3SemiBold: TextStyle.lerp(bodyB3SemiBold, other.bodyB3SemiBold, t)!,
      bodyB3Bold: TextStyle.lerp(bodyB3Bold, other.bodyB3Bold, t)!,
      bodyB4Regular: TextStyle.lerp(bodyB4Regular, other.bodyB4Regular, t)!,
      bodyB4Medium: TextStyle.lerp(bodyB4Medium, other.bodyB4Medium, t)!,
      bodyB4Bold: TextStyle.lerp(bodyB4Bold, other.bodyB4Bold, t)!,
      bodyB5Regular: TextStyle.lerp(bodyB5Regular, other.bodyB5Regular, t)!,
      bodyB5Medium: TextStyle.lerp(bodyB5Medium, other.bodyB5Medium, t)!,
      bodyB5Bold: TextStyle.lerp(bodyB5Bold, other.bodyB5Bold, t)!,
    );
  }
}
