import 'package:flutter/material.dart';

import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../design_system/typography/app_typography.dart';
import 'auth_colors.dart';

/// Shared shell for the Login and Sign-Up screens: a royal-blue hero with the
/// Cleanzy mascot, overlaid by a scrollable white card that carries the
/// screen's [title], [subtitle] and form [children].
///
/// The mascot sits between the hero background and the card so the card's
/// rounded top tucks under it — the mascot's lower body is hidden behind the
/// card exactly as in the design. The whole thing lives in one scroll view so
/// it stays reachable when the keyboard is up.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
    this.formKey,
  });

  final String title;
  final String subtitle;

  /// The card body below the header (form fields, buttons, footer link).
  final List<Widget> children;

  /// When provided, the card body is wrapped in a [Form] with this key so the
  /// page can validate its inputs.
  final GlobalKey<FormState>? formKey;

  // Fractions/offsets tuned to the design; the card overlaps the hero and the
  // mascot overhangs the card's rounded top.
  static const double _heroFraction = 0.42;
  static const double _minHeroHeight = 300;
  static const double _maxHeroHeight = 430;
  static const double _cardOverlap = 34;
  static const double _cardRadius = 34;

  /// The mascot is drawn taller than the hero so it fills it and its lower
  /// body tucks well behind the card. Its head sits just below the status bar.
  static const double _mascotScale = 1.32;
  static const double _mascotTopGap = 12;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final heroHeight = size.height * _heroFraction;
    final clampedHero = heroHeight.clamp(_minHeroHeight, _maxHeroHeight);

    final cardTop = clampedHero - _cardOverlap;
    final mascotHeight = clampedHero * _mascotScale;
    final mascotTop = topInset + _mascotTopGap;

    return Scaffold(
      backgroundColor: AuthColors.heroDeep,
      body: SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: size.height),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Hero background: gradient glow + floating bubbles.
              SizedBox(height: clampedHero, width: double.infinity, child: const _HeroBackground()),
              // Mascot, overhanging the card's top edge.
              Positioned(
                top: mascotTop,
                left: 0,
                right: 0,
                child: Center(
                  child: Image.asset(
                    AppIcons.onboardingPickup,
                    height: mascotHeight,
                    fit: BoxFit.fitHeight,
                    cacheHeight: (mascotHeight * MediaQuery.devicePixelRatioOf(context)).round(),
                  ),
                ),
              ),
              // White card carrying the header + form. Constrained to reach
              // the screen's bottom so no hero-blue shows beneath it when the
              // form is short.
              Padding(
                padding: EdgeInsets.only(top: cardTop),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: size.height - cardTop),
                  child: DecoratedBox(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.vertical(top: Radius.circular(_cardRadius)),
                      boxShadow: [
                        BoxShadow(color: Color(0x14000000), blurRadius: 24, offset: Offset(0, -6)),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.space20,
                        AppSpacing.space20 + AppSpacing.space8,
                        AppSpacing.space20,
                        AppSpacing.space20,
                      ),
                      child: Form(
                        key: formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _Header(title: title, subtitle: subtitle),
                            const SizedBox(height: AppSpacing.space20 + AppSpacing.space4),
                            ...children,
                            SizedBox(
                              height: MediaQuery.paddingOf(context).bottom + AppSpacing.space8,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final typography = AppTypography.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: typography.headingH5.copyWith(color: AppColors.textPrimary, fontSize: 28),
        ),
        const SizedBox(height: AppSpacing.space8),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: typography.bodyB3Regular.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

/// The royal-blue gradient header with a soft radial glow and a scatter of
/// translucent bubbles behind the mascot.
class _HeroBackground extends StatelessWidget {
  const _HeroBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.2),
          radius: 0.95,
          colors: [AuthColors.heroGlow, AuthColors.heroBlue, AuthColors.heroDeep],
          stops: [0.0, 0.6, 1.0],
        ),
      ),
      child: _Bubbles(),
    );
  }
}

class _Bubbles extends StatelessWidget {
  const _Bubbles();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        // Fractional positions/sizes so the scatter scales with the hero.
        final bubbles = <(double, double, double)>[
          (0.12, 0.30, 16),
          (0.08, 0.46, 10),
          (0.86, 0.26, 18),
          (0.90, 0.44, 11),
          (0.20, 0.14, 8),
          (0.78, 0.13, 7),
        ];
        return Stack(
          children: [
            for (final (fx, fy, d) in bubbles)
              Positioned(
                left: w * fx,
                top: h * fy,
                child: Container(
                  width: d,
                  height: d,
                  decoration: const BoxDecoration(color: AuthColors.bubble, shape: BoxShape.circle),
                ),
              ),
          ],
        );
      },
    );
  }
}
