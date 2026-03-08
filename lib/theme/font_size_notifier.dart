import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ValueNotifier that can be used globally to switch font sizes across the app
// Usage: FontSizeNotifier.instance.setSmall();, .setMedium(), ...
class FontSizeNotifier extends ValueNotifier<FontSizeOption> {
  FontSizeNotifier._(super.value);

  static final FontSizeNotifier instance =
      FontSizeNotifier._(FontSizeOption.small);

  static const _key = 'font_size';

  String get label => value.label;
  double get scaleFactor => value.scaleFactor;

  /// Call once at startup (after [WidgetsFlutterBinding.ensureInitialized]).
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) {
      instance.value = FontSizeOption.values.firstWhere(
        (o) => o.label == saved,
        orElse: () => FontSizeOption.small,
      );
    }
  }

  void _set(FontSizeOption option) {
    value = option;
    SharedPreferences.getInstance().then((p) => p.setString(_key, option.label));
  }

  void setSmall() => _set(FontSizeOption.small);
  void setMedium() => _set(FontSizeOption.medium);
  void setLarge() => _set(FontSizeOption.large);

  void setByLabel(String label) {
    _set(FontSizeOption.values.firstWhere(
      (o) => o.label == label,
      orElse: () => FontSizeOption.small,
    ));
  }
}

// Font scaling is done through MediaQuery in main.dart
// to change how big fonts need to scale linearly across the app, change these values
enum FontSizeOption {
  small('Small', 1.0),
  medium('Medium', 1.15),
  large('Large', 1.3);

  const FontSizeOption(this.label, this.scaleFactor);
  final String label;
  final double scaleFactor;
}
