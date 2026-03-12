import 'package:flutter/material.dart';

/// A named set of accent colours. The dark/light base backgrounds stay the
/// same; only the interactive accents change.
enum ColorPalette {
  bloom,    // default pink/magenta
  ocean,    // cyan/blue
  forest,   // green
  sunset,   // orange/coral
  lavender; // purple

  String get label {
    switch (this) {
      case ColorPalette.bloom:    return 'Bloom';
      case ColorPalette.ocean:    return 'Ocean';
      case ColorPalette.forest:   return 'Forest';
      case ColorPalette.sunset:   return 'Sunset';
      case ColorPalette.lavender: return 'Lavender';
    }
  }

  // ── Swatch shown in the picker ──────────────────────────────────────────
  Color get swatch {
    switch (this) {
      case ColorPalette.bloom:    return const Color(0xFFFF4FD8);
      case ColorPalette.ocean:    return const Color(0xFF00BCD4);
      case ColorPalette.forest:   return const Color(0xFF4CAF50);
      case ColorPalette.sunset:   return const Color(0xFFFF6B35);
      case ColorPalette.lavender: return const Color(0xFF9C63FF);
    }
  }

  // ── Dark-mode accents ───────────────────────────────────────────────────
  Color get darkAccent {
    switch (this) {
      case ColorPalette.bloom:    return const Color(0xFFFF4FD8);
      case ColorPalette.ocean:    return const Color(0xFF26D0E2);
      case ColorPalette.forest:   return const Color(0xFF66BB6A);
      case ColorPalette.sunset:   return const Color(0xFFFF7043);
      case ColorPalette.lavender: return const Color(0xFFB07EFF);
    }
  }

  Color get darkPrimaryButton {
    switch (this) {
      case ColorPalette.bloom:    return const Color(0xFFFFC1E5);
      case ColorPalette.ocean:    return const Color(0xFFB2EBF2);
      case ColorPalette.forest:   return const Color(0xFFC8E6C9);
      case ColorPalette.sunset:   return const Color(0xFFFFCCBC);
      case ColorPalette.lavender: return const Color(0xFFDDC4FF);
    }
  }

  Color get darkSecondaryButton {
    switch (this) {
      case ColorPalette.bloom:    return const Color(0xFF8EC3FF);
      case ColorPalette.ocean:    return const Color(0xFF4DD0E1);
      case ColorPalette.forest:   return const Color(0xFF81C784);
      case ColorPalette.sunset:   return const Color(0xFFFFB74D);
      case ColorPalette.lavender: return const Color(0xFFCE93D8);
    }
  }

  // ── Light-mode accents ──────────────────────────────────────────────────
  Color get lightAccent {
    switch (this) {
      case ColorPalette.bloom:    return const Color(0xFFE8389C);
      case ColorPalette.ocean:    return const Color(0xFF0097A7);
      case ColorPalette.forest:   return const Color(0xFF388E3C);
      case ColorPalette.sunset:   return const Color(0xFFE64A19);
      case ColorPalette.lavender: return const Color(0xFF7B3FE4);
    }
  }

  Color get lightPrimaryButton {
    switch (this) {
      case ColorPalette.bloom:    return const Color(0xFFFFC1E5);
      case ColorPalette.ocean:    return const Color(0xFFB2EBF2);
      case ColorPalette.forest:   return const Color(0xFFC8E6C9);
      case ColorPalette.sunset:   return const Color(0xFFFFCCBC);
      case ColorPalette.lavender: return const Color(0xFFDDC4FF);
    }
  }

  Color get lightSecondaryButton {
    switch (this) {
      case ColorPalette.bloom:    return const Color(0xFF6BAEFF);
      case ColorPalette.ocean:    return const Color(0xFF00ACC1);
      case ColorPalette.forest:   return const Color(0xFF43A047);
      case ColorPalette.sunset:   return const Color(0xFFF4511E);
      case ColorPalette.lavender: return const Color(0xFF9C4DCC);
    }
  }
}
