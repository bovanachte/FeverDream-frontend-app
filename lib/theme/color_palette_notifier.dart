import 'package:feverdream_frontend/theme/color_palette.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ColorPaletteNotifier extends ValueNotifier<ColorPalette> {
  ColorPaletteNotifier._(super.value);

  static final ColorPaletteNotifier instance =
      ColorPaletteNotifier._(ColorPalette.bloom);

  static const _key = 'color_palette';

  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_key);
    if (saved != null) {
      instance.value = ColorPalette.values.firstWhere(
        (p) => p.name == saved,
        orElse: () => ColorPalette.bloom,
      );
    }
  }

  void setPalette(ColorPalette palette) {
    value = palette;
    SharedPreferences.getInstance().then((p) => p.setString(_key, palette.name));
  }
}
