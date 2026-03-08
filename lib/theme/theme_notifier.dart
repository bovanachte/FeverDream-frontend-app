import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Global [ValueNotifier] that drives theme switching across the app.
///
/// Usage from anywhere:
///   ThemeNotifier.instance.setDark();
///   ThemeNotifier.instance.setLight();
///   ThemeNotifier.instance.setSystem();
class ThemeNotifier extends ValueNotifier<ThemeMode> {
  ThemeNotifier._(super.value);

  static final ThemeNotifier instance = ThemeNotifier._(ThemeMode.system);

  static const _key = 'theme_mode';

  bool get isDark => value == ThemeMode.dark;
  bool get isSystem => value == ThemeMode.system;

  /// Call once at startup (after [WidgetsFlutterBinding.ensureInitialized]).
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    switch (prefs.getString(_key)) {
      case 'dark':
        instance.value = ThemeMode.dark;
      case 'light':
        instance.value = ThemeMode.light;
      default:
        instance.value = ThemeMode.system;
    }
  }

  void setDark() => _set(ThemeMode.dark, 'dark');
  void setLight() => _set(ThemeMode.light, 'light');
  void setSystem() => _set(ThemeMode.system, 'system');

  void toggle() {
    isDark ? setLight() : setDark();
  }

  void _set(ThemeMode mode, String key) {
    value = mode;
    SharedPreferences.getInstance().then((p) => p.setString(_key, key));
  }
}
