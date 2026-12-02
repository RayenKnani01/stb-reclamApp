import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// App-wide UI locale. Cached locally so it takes effect instantly on the
/// next launch (before any network call resolves), and mirrored to the
/// backend's `preferences.language` once the user picks one from Settings
/// so it follows them across devices.
class LocaleController extends ValueNotifier<Locale> {
  LocaleController({FlutterSecureStorage? storage})
      : _storage = storage ?? const FlutterSecureStorage(),
        super(const Locale('fr'));

  static const _key = 'app_locale';
  final FlutterSecureStorage _storage;

  Future<void> loadCached() async {
    final code = await _storage.read(key: _key);
    if (code != null) value = Locale(code);
  }

  Future<void> setLocale(String languageCode) async {
    if (value.languageCode == languageCode) return;
    value = Locale(languageCode);
    await _storage.write(key: _key, value: languageCode);
  }
}
