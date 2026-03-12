import 'package:feverdream_frontend/theme/color_palette.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';

const _pageTransitionsTheme = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: CupertinoPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
  },
);

ThemeData buildDarkTheme([ColorPalette palette = ColorPalette.bloom]) {
  final colors = AppColors.dark(palette);
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'DMSans',
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.darkAccent,
      brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: colors.scaffoldBackground,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.headerBackground,
      foregroundColor: colors.textPrimary,
      systemOverlayStyle: SystemUiOverlayStyle.light,
    ),
    pageTransitionsTheme: _pageTransitionsTheme,
    extensions: [colors],
  );
}

ThemeData buildLightTheme([ColorPalette palette = ColorPalette.bloom]) {
  final colors = AppColors.light(palette);
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'DMSans',
    colorScheme: ColorScheme.fromSeed(
      seedColor: palette.lightAccent,
      brightness: Brightness.light,
    ),
    scaffoldBackgroundColor: colors.scaffoldBackground,
    appBarTheme: AppBarTheme(
      backgroundColor: colors.headerBackground,
      foregroundColor: colors.textPrimary,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
    ),
    pageTransitionsTheme: _pageTransitionsTheme,
    extensions: [colors],
  );
}
