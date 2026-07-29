import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/config/env.dart';
import 'core/localization/app_localizations.dart';
import 'core/localization/locale_cubit.dart';
import 'core/localization/locale_store.dart';
import 'core/storage/onboarding_store.dart';
import 'design_system/theme/app_theme.dart';
import 'di/injection_container.dart' as di;
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'routing/app_router.dart';

Future<void> main() async {
  // Required before any async work in main.
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment configuration before anything else.
  await dotenv.load(fileName: '.env');

  // Initialize Supabase — the DI graph and Supabase-backed data sources depend
  // on Supabase.instance already existing. Values come from the centralized
  // Env helper (the single reader of dotenv).
  await Supabase.initialize(url: Env.supabaseUrl, publishableKey: Env.supabasePublishableKey);

  // Device-local prefs, awaited once so the onboarding flag can be read
  // synchronously by the router guard and the splash screen.
  final prefs = await SharedPreferences.getInstance();

  di.configureDependencies();
  di.getIt.registerSingleton<OnboardingStore>(OnboardingStore(prefs));
  di.getIt.registerSingleton<LocaleStore>(LocaleStore(prefs));

  runApp(LaundryApp(onboarding: di.getIt<OnboardingStore>(), localeStore: di.getIt<LocaleStore>()));
}

class LaundryApp extends StatelessWidget {
  LaundryApp({super.key, required OnboardingStore onboarding, required LocaleStore localeStore})
    // The app-scoped AuthCubit is resolved once here and shared by both the
    // widget tree (via BlocProvider.value) and the router factory, so the
    // router's redirect observes the exact same auth session the UI mutates.
    : _authCubit = di.getIt<AuthCubit>(),
      _localeCubit = LocaleCubit(localeStore) {
    _router = createAppRouter(authCubit: _authCubit, onboarding: onboarding);
  }

  final AuthCubit _authCubit;
  final LocaleCubit _localeCubit;
  late final GoRouter _router;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        // App-scoped, not per-route like every other cubit (see
        // `app_router.dart`): auth session and locale are shared by every
        // screen, so they're provided once at the root.
        BlocProvider<AuthCubit>.value(value: _authCubit),
        BlocProvider<LocaleCubit>.value(value: _localeCubit),
      ],
      // Rebuild MaterialApp when the locale changes so the whole app
      // re-localizes: RTL layout + the Cairo type scale for Arabic.
      child: BlocBuilder<LocaleCubit, Locale>(
        builder: (context, locale) {
          return MaterialApp.router(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(locale: locale),
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
