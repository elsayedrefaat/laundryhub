import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/storage/onboarding_store.dart';
import '../../../../design_system/colors/app_colors.dart';
import '../../../../design_system/icons/app_icons.dart';
import '../../../../design_system/spacing/app_spacing.dart';
import '../../../../di/injection_container.dart' as di;
import '../../../../routing/app_routes.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';

/// The app's launch screen — a branded gradient with the logo lockup,
/// shown briefly before handing off to Home.
///
/// No data is loaded here and no user interaction happens, so this is a
/// plain [StatefulWidget] with a timer rather than a Cubit-backed feature
/// slice — there is no state to model beyond "how long have we waited".
class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  static const _displayDuration = Duration(seconds: 2);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(_displayDuration, _goToNextScreen);
  }

  /// After the branded delay, route to the correct start screen based on
  /// session + onboarding state, so an already-signed-in user goes straight
  /// to Home instead of the (Splash → Onboarding → Login) funnel. The
  /// router's `redirect` guard is the safety net if any input changes
  /// between here and the navigation.
  void _goToNextScreen() {
    if (!mounted) return;
    final isAuthenticated = context.read<AuthCubit>().state is AuthAuthenticated;
    if (isAuthenticated) {
      context.go(AppRoutes.home);
      return;
    }
    final hasSeenOnboarding = di.getIt<OnboardingStore>().hasSeenOnboarding;
    context.go(hasSeenOnboarding ? AppRoutes.login : AppRoutes.onboarding);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          // Figma specifies a 186.81° linear gradient — approximated here
          // as a straight top-to-bottom gradient (~7° off), the same
          // negligible-difference approximation already used by the Home
          // promo banner's gradient.
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: [0.317, 0.803],
            colors: [AppColors.gradientBlueStart, AppColors.gradientBlueEnd],
          ),
        ),
        child: const Center(child: _LogoLockup()),
      ),
    );
  }
}

class _LogoLockup extends StatelessWidget {
  const _LogoLockup();

  /// The reference width (a standard phone) the Figma lockup was designed
  /// at — [_scaleFor] is 1.0 here, so nothing changes on phones; it grows
  /// (capped) on tablets/desktop so the lockup isn't lost on a much wider
  /// canvas, matching the clamped-scale pattern already used by
  /// `auth_scaffold.dart` and `onboarding_illustration.dart`.
  static const double _referenceWidth = 375;
  static const double _maxScale = 1.6;

  static double _scaleFor(double width) => (width / _referenceWidth).clamp(1.0, _maxScale);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = _scaleFor(MediaQuery.sizeOf(context).width);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(AppIcons.splashLogo, width: 86 * scale, height: 94 * scale),
            SizedBox(width: AppSpacing.space12 * scale),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Figma sets this wordmark in "Surgena" — a font explicitly
                // licensed "personal use only", which cannot be bundled into a
                // production app. Substituted with the app's own bundled
                // Nunito at a heavy weight as the closest safe match; see
                // docs/design-system/typography.md and
                // docs/development/technical_debt.md for the licensing
                // rationale and the plan to source a commercially-licensed
                // replacement.
                Text(
                  'Cleanzy',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 40 * scale,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textInverse,
                    height: 1,
                  ),
                ),
                SizedBox(height: AppSpacing.space4 * scale),
                // Figma's tagline font ("The Year of Handicrafts") has the
                // same bundling concern as the wordmark font above —
                // substituted with Nunito Medium for the same reason.
                Text(
                  'Clean you can trust',
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 12 * scale,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textInverse,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
