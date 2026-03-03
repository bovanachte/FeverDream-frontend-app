import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';

const _pageTransitionsTheme = PageTransitionsTheme(
  builders: {
    TargetPlatform.android: CupertinoPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
  },
);

ThemeData buildDarkTheme() {
  final colors = AppColors.dark();
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: 'DMSans',
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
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

ThemeData buildLightTheme() {
  final colors = AppColors.light();
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: 'DMSans',
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colors.deepPurple,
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
