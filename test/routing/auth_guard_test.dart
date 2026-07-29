import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_app/routing/app_routes.dart';
import 'package:laundry_app/routing/auth_guard.dart';

void main() {
  group('resolveAuthRedirect', () {
    test('splash is always allowed to render', () {
      expect(
        resolveAuthRedirect(
          location: AppRoutes.splash,
          isAuthenticated: false,
          hasSeenOnboarding: false,
        ),
        isNull,
      );
      expect(
        resolveAuthRedirect(
          location: AppRoutes.splash,
          isAuthenticated: true,
          hasSeenOnboarding: true,
        ),
        isNull,
      );
    });

    group('unauthenticated', () {
      test('first launch is forced to onboarding', () {
        expect(
          resolveAuthRedirect(
            location: AppRoutes.home,
            isAuthenticated: false,
            hasSeenOnboarding: false,
          ),
          AppRoutes.onboarding,
        );
      });

      test('onboarding route itself is allowed on first launch', () {
        expect(
          resolveAuthRedirect(
            location: AppRoutes.onboarding,
            isAuthenticated: false,
            hasSeenOnboarding: false,
          ),
          isNull,
        );
      });

      test('after onboarding, a protected route redirects to login', () {
        expect(
          resolveAuthRedirect(
            location: AppRoutes.home,
            isAuthenticated: false,
            hasSeenOnboarding: true,
          ),
          AppRoutes.login,
        );
        expect(
          resolveAuthRedirect(
            location: AppRoutes.orders,
            isAuthenticated: false,
            hasSeenOnboarding: true,
          ),
          AppRoutes.login,
        );
      });

      test('login and signup are allowed once onboarding is seen', () {
        expect(
          resolveAuthRedirect(
            location: AppRoutes.login,
            isAuthenticated: false,
            hasSeenOnboarding: true,
          ),
          isNull,
        );
        expect(
          resolveAuthRedirect(
            location: AppRoutes.signup,
            isAuthenticated: false,
            hasSeenOnboarding: true,
          ),
          isNull,
        );
      });
    });

    group('authenticated', () {
      test('is kept out of the pre-auth funnel', () {
        for (final loc in [AppRoutes.login, AppRoutes.signup, AppRoutes.onboarding]) {
          expect(
            resolveAuthRedirect(location: loc, isAuthenticated: true, hasSeenOnboarding: true),
            AppRoutes.home,
            reason: '$loc should redirect an authenticated user home',
          );
        }
      });

      test('is allowed on protected routes', () {
        expect(
          resolveAuthRedirect(
            location: AppRoutes.home,
            isAuthenticated: true,
            hasSeenOnboarding: true,
          ),
          isNull,
        );
        expect(
          resolveAuthRedirect(
            location: AppRoutes.orderDetail,
            isAuthenticated: true,
            hasSeenOnboarding: true,
          ),
          isNull,
        );
      });
    });
  });
}
