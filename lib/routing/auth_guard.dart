import 'app_routes.dart';

/// Pure, side-effect-free routing guard used by `GoRouter.redirect`.
///
/// Factored out of the router so it can be unit-tested directly (see
/// `test/routing/auth_guard_test.dart`) without spinning up a widget tree.
/// Returns the location to redirect to, or `null` to allow the requested
/// [location].
///
/// Rules:
/// - The splash screen is always allowed to display; it self-navigates after
///   its branded delay (and this guard corrects it if it picks wrong).
/// - Unauthenticated + onboarding not yet seen → onboarding.
/// - Unauthenticated + onboarding seen → login (unless already heading to an
///   auth screen or onboarding).
/// - Authenticated users are kept out of the pre-auth funnel (onboarding /
///   login / signup) and sent to home.
String? resolveAuthRedirect({
  required String location,
  required bool isAuthenticated,
  required bool hasSeenOnboarding,
}) {
  // Let the splash render; it decides where to go once its timer elapses.
  if (location == AppRoutes.splash) return null;

  final goingToAuth = location == AppRoutes.login || location == AppRoutes.signup;
  final goingToOnboarding = location == AppRoutes.onboarding;

  if (!isAuthenticated) {
    if (!hasSeenOnboarding && !goingToOnboarding) return AppRoutes.onboarding;
    if (hasSeenOnboarding && !goingToAuth && !goingToOnboarding) return AppRoutes.login;
    return null;
  }

  // Authenticated: never show splash-funnel screens.
  if (goingToAuth || goingToOnboarding) return AppRoutes.home;
  return null;
}
