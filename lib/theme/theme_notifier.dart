import 'package:flutter/material.dart';

/// Global [ValueNotifier] that drives theme switching across the app.
///
/// Usage from anywhere:
///   ThemeNotifier.instance.setDark();
///   ThemeNotifier.instance.setLight();
///   ThemeNotifier.instance.setSystem();
class ThemeNotifier extends ValueNotifier<ThemeMode> {
  ThemeNotifier._(super.value);

  static final ThemeNotifier instance = ThemeNotifier._(ThemeMode.dark);

  bool get isDark => value == ThemeMode.dark;
  bool get isSystem => value == ThemeMode.system;

  void setDark() => value = ThemeMode.dark;
  void setLight() => value = ThemeMode.light;
  void setSystem() => value = ThemeMode.system;

  void toggle() {
    value = (value == ThemeMode.dark) ? ThemeMode.light : ThemeMode.dark;
  }
}
