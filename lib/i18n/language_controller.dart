import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Simple app-wide locale controller that persists the selected language
/// and notifies listeners (MyApp via AnimatedBuilder) to rebuild.
class LanguageController extends ChangeNotifier {
  static const _prefsKey = 'app_locale_code';

  /// Globally accessible instance (set by [init]).
  static late final LanguageController instance;

  Locale _locale;
  LanguageController._(this._locale);

  /// Call once at startup to load saved locale and create [instance].
  static Future<LanguageController> init() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_prefsKey);

    final loaded = switch (code) {
      'ar' => const Locale('ar'),
      'fr' => const Locale('fr'),
      'it' => const Locale('it'),
      'de' => const Locale('de'),
      'es' => const Locale('es'),
      _ => const Locale('en'),
    };

    instance = LanguageController._(loaded);
    return instance;
  }

  /// Current locale used by MaterialApp.
  Locale get locale => _locale;

  /// Update app locale and persist it.
  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) return;
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, locale.languageCode);
    notifyListeners();
  }
}
