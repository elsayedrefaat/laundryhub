import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:laundry_app/core/localization/locale_store.dart';
import 'package:laundry_app/core/storage/onboarding_store.dart';
import 'package:laundry_app/di/injection_container.dart' as di;
import 'package:laundry_app/main.dart';

/// A no-op, in-memory stand-in for the PKCE code-verifier storage Supabase
/// otherwise backs with `shared_preferences` — which needs platform channels
/// this test environment doesn't provide.
class _InMemoryGotrueAsyncStorage extends GotrueAsyncStorage {
  final _store = <String, String>{};

  @override
  Future<String?> getItem({required String key}) async => _store[key];

  @override
  Future<void> setItem({required String key, required String value}) async => _store[key] = value;

  @override
  Future<void> removeItem({required String key}) async => _store.remove(key);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await Supabase.initialize(
      url: 'https://test.supabase.co',
      publishableKey: 'test-publishable-key',
      authOptions: FlutterAuthClientOptions(
        localStorage: const EmptyLocalStorage(),
        pkceAsyncStorage: _InMemoryGotrueAsyncStorage(),
      ),
    );
  });

  late OnboardingStore onboarding;
  late LocaleStore localeStore;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await GetIt.instance.reset();
    di.configureDependencies();
    onboarding = OnboardingStore(prefs);
    localeStore = LocaleStore(prefs);
    GetIt.instance.registerSingleton<OnboardingStore>(onboarding);
    GetIt.instance.registerSingleton<LocaleStore>(localeStore);
  });

  LaundryApp buildApp() => LaundryApp(onboarding: onboarding, localeStore: localeStore);

  testWidgets('first launch: splash -> onboarding -> login', (tester) async {
    await tester.pumpWidget(buildApp());
    // GoRouter resolves its initial location (incl. running `redirect`, even
    // though it's synchronous here) one frame after the first pump.
    await tester.pump();

    // Splash shows the brand.
    expect(find.text('Cleanzy'), findsOneWidget);

    // After the splash timer, an unauthenticated first-launch user lands on
    // onboarding (router guard + splash decision agree).
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Fresh Clothes, Zero Hassle'), findsOneWidget);

    // Skipping onboarding persists the flag and lands on Login.
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back!'), findsOneWidget);
    expect(onboarding.hasSeenOnboarding, isTrue);
  });

  testWidgets('returning user who has seen onboarding skips straight to login', (tester) async {
    await onboarding.markSeen();
    await tester.pumpWidget(buildApp());
    // GoRouter resolves its initial location (incl. running `redirect`) one
    // frame after the first pump — needed before Splash's own timer starts.
    await tester.pump();

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    // Onboarding is not shown again; the guard routes an unauthenticated,
    // onboarding-seen user to Login.
    expect(find.text('Fresh Clothes, Zero Hassle'), findsNothing);
    expect(find.text('Welcome Back!'), findsOneWidget);
  });
}
