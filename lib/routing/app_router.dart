import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../di/injection_container.dart' as di;
import '../design_system/widgets/error_state.dart';
import '../core/storage/onboarding_store.dart';
import '../features/addresses/domain/entities/saved_address.dart';
import '../features/addresses/presentation/cubit/addresses_cubit.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/auth/presentation/cubit/auth_state.dart';
import '../features/addresses/presentation/pages/add_edit_address_page.dart';
import '../features/addresses/presentation/pages/saved_addresses_page.dart';
import '../features/create_order/presentation/cubit/create_order_cubit.dart';
import '../features/create_order/presentation/pages/bag_items_page.dart';
import '../features/create_order/presentation/pages/review_page.dart';
import '../features/create_order/presentation/pages/schedule_page.dart';
import '../features/create_order/presentation/pages/select_service_page.dart';
import '../features/home/presentation/cubit/home_cubit.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../features/auth/presentation/pages/login_page.dart';
import '../features/auth/presentation/pages/signup_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/onboarding/presentation/pages/onboarding_page.dart';
import '../features/orders/domain/entities/tracked_order.dart';
import '../features/orders/presentation/cubit/orders_cubit.dart';
import '../features/orders/presentation/pages/order_detail_page.dart';
import '../features/orders/presentation/pages/orders_page.dart';
import '../features/profile/domain/entities/profile_data.dart';
import '../features/profile/presentation/cubit/profile_cubit.dart';
import '../features/profile/presentation/pages/edit_profile_page.dart';
import '../features/profile/presentation/pages/help_support_page.dart';
import '../features/profile/presentation/pages/language_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/profile/presentation/pages/security_page.dart';
import '../features/splash/presentation/pages/splash_page.dart';
import 'app_routes.dart';
import 'app_shell.dart';
import 'auth_guard.dart';
import 'create_order_prefill.dart';
import 'go_router_refresh_stream.dart';

/// Builds the app's router, wired to the app-scoped [authCubit] and the
/// device-local [onboarding] flag so navigation is auth-aware.
///
/// Each top-level route provides its own feature-scoped Cubit so a Cubit's
/// lifecycle matches its screen's, rather than living for the whole app. The
/// four Create Order steps share a single [CreateOrderCubit] via a
/// [ShellRoute], so the draft survives navigation between steps but is
/// disposed once the whole flow is left. The three tab-root screens (Home,
/// Orders, Profile) share a single [AppShell] via a
/// [StatefulShellRoute.indexedStack] — see [AppShell] for why a plain
/// [ShellRoute] isn't enough to keep their nav bar fixed.
///
/// Authorization: [refreshListenable] re-runs [redirect] whenever [authCubit]
/// emits (sign-in, sign-out, or a token-expiry-driven session drop), so the
/// guard in [resolveAuthRedirect] keeps unauthenticated users out of the app
/// and authenticated users out of the splash/onboarding/auth funnel — with no
/// per-screen navigation code.
GoRouter createAppRouter({required AuthCubit authCubit, required OnboardingStore onboarding}) {
  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: GoRouterRefreshStream(authCubit.stream),
    redirect: (context, state) => resolveAuthRedirect(
      location: state.matchedLocation,
      isAuthenticated: authCubit.state is AuthAuthenticated,
      hasSeenOnboarding: onboarding.hasSeenOnboarding,
    ),
    routes: [
      GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashPage()),
      GoRoute(path: AppRoutes.onboarding, builder: (context, state) => const OnboardingPage()),
      GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginPage()),
      GoRoute(path: AppRoutes.signup, builder: (context, state) => const SignupPage()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) =>
                    BlocProvider(create: (_) => di.getIt<HomeCubit>(), child: const HomePage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.orders,
                builder: (context, state) =>
                    BlocProvider(create: (_) => di.getIt<OrdersCubit>(), child: const OrdersPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                builder: (context, state) => BlocProvider(
                  create: (_) => di.getIt<ProfileCubit>(),
                  child: const ProfilePage(),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.orderDetail,
        builder: (context, state) {
          final order = state.extra;
          // `extra` is in-memory only — it doesn't survive state restoration
          // (e.g. Android reclaiming a backgrounded app) or a Flutter Web
          // refresh, so a route that depends on it must degrade gracefully
          // rather than force-unwrap a value that may not be there.
          if (order is! TrackedOrder) {
            return const _MissingNavigationDataPage(fallbackRoute: AppRoutes.orders);
          }
          return BlocProvider(
            create: (_) => di.getIt<OrdersCubit>(),
            child: OrderDetailPage(order: order),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.editProfile,
        builder: (context, state) {
          final profile = state.extra;
          if (profile is! ProfileData) {
            return const _MissingNavigationDataPage(fallbackRoute: AppRoutes.profile);
          }
          return BlocProvider(
            create: (_) => di.getIt<ProfileCubit>(),
            child: EditProfilePage(profile: profile),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.language,
        builder: (context, state) {
          final profile = state.extra;
          if (profile is! ProfileData) {
            return const _MissingNavigationDataPage(fallbackRoute: AppRoutes.profile);
          }
          return BlocProvider(
            create: (_) => di.getIt<ProfileCubit>(),
            child: LanguagePage(profile: profile),
          );
        },
      ),
      GoRoute(
        path: AppRoutes.security,
        builder: (context, state) {
          final profile = state.extra;
          if (profile is! ProfileData) {
            return const _MissingNavigationDataPage(fallbackRoute: AppRoutes.profile);
          }
          return BlocProvider(
            create: (_) => di.getIt<ProfileCubit>(),
            child: SecurityPage(profile: profile),
          );
        },
      ),
      GoRoute(path: AppRoutes.helpSupport, builder: (context, state) => const HelpSupportPage()),
      GoRoute(
        path: AppRoutes.notifications,
        builder: (context, state) => BlocProvider(
          create: (_) => di.getIt<NotificationsCubit>(),
          child: const NotificationsPage(),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return BlocProvider(create: (_) => di.getIt<CreateOrderCubit>(), child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.createOrderSelectService,
            builder: (context, state) => const SelectServicePage(),
          ),
          GoRoute(
            path: AppRoutes.createOrderBagItems,
            builder: (context, state) => BagItemsPage(prefill: state.extra as CreateOrderPrefill?),
          ),
          GoRoute(
            path: AppRoutes.createOrderSchedule,
            builder: (context, state) => const SchedulePage(),
          ),
          GoRoute(
            path: AppRoutes.createOrderReview,
            builder: (context, state) => const ReviewPage(),
          ),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) {
          return BlocProvider(create: (_) => di.getIt<AddressesCubit>(), child: child);
        },
        routes: [
          GoRoute(
            path: AppRoutes.savedAddresses,
            builder: (context, state) => const SavedAddressesPage(),
          ),
          GoRoute(
            path: AppRoutes.addAddress,
            builder: (context, state) =>
                AddEditAddressPage(existingAddress: state.extra as SavedAddress?),
          ),
        ],
      ),
    ],
  );
}

/// Shown instead of crashing when a route that expects its data via `extra`
/// is reached without it. Only reachable in practice through state
/// restoration, a deep link, or a Flutter Web page refresh — normal in-app
/// navigation always supplies `extra`.
class _MissingNavigationDataPage extends StatelessWidget {
  const _MissingNavigationDataPage({required this.fallbackRoute});

  final String fallbackRoute;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ErrorState(
          message: "We couldn't load this screen. Please go back and try again.",
          onRetry: () => context.go(fallbackRoute),
        ),
      ),
    );
  }
}
