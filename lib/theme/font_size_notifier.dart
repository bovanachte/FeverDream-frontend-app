import 'package:flutter/material.dart';

// ValueNotifier that can be used globally to switch font sizes across the app
// Usage: FontSizeNotifier.instance.setSmall();, .setMedium(), ...
class FontSizeNotifier extends ValueNotifier<FontSizeOption> {
  FontSizeNotifier._(super.value);

  static final FontSizeNotifier instance =
      FontSizeNotifier._(FontSizeOption.small);

  String get label => value.label;
  double get scaleFactor => value.scaleFactor;

  void setSmall() => value = FontSizeOption.small;
  void setMedium() => value = FontSizeOption.medium;
  void setLarge() => value = FontSizeOption.large;

  void setByLabel(String label) {
    value = FontSizeOption.values.firstWhere(
      (o) => o.label == label,
      orElse: () => FontSizeOption.small,
    );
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
