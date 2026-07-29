import 'dart:async';

import 'package:flutter/foundation.dart';

/// Adapts a [Stream] into a [Listenable] so it can drive `GoRouter`'s
/// `refreshListenable`. Every stream event triggers a router re-evaluation of
/// its `redirect`, which is how sign-in / sign-out / token-expiry (all emitted
/// by `AuthCubit`) automatically re-gate navigation.
///
/// This is the canonical GoRouter pattern for bridging BLoC/Cubit streams to
/// the router.
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
