import 'dart:ui';

import 'package:flutter_bloc/flutter_bloc.dart';

import 'app_localizations.dart';
import 'locale_store.dart';

/// App-scoped holder of the active [Locale]. Changing it rebuilds
/// `MaterialApp` (see `main.dart`) so the whole app re-localizes — including
/// switching to the Cairo type scale and RTL layout for Arabic — and persists
/// the choice via [LocaleStore].
class LocaleCubit extends Cubit<Locale> {
  LocaleCubit(this._store) : super(_initialLocale(_store));

  final LocaleStore _store;

  static Locale _initialLocale(LocaleStore store) {
    final saved = store.languageCode;
    if (saved != null && _isSupported(saved)) return Locale(saved);
    return const Locale('en');
  }

  static bool _isSupported(String code) =>
      AppLocalizations.supportedLocales.any((l) => l.languageCode == code);

  /// Switches to [languageCode] (`en` / `ar`) and persists it. No-op for an
  /// unsupported code.
  Future<void> setLanguage(String languageCode) async {
    if (!_isSupported(languageCode) || languageCode == state.languageCode) return;
    await _store.save(languageCode);
    emit(Locale(languageCode));
  }
}
