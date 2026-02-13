import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'app_colors.dart';

ThemeData buildDarkTheme() {
  final colors = AppColors.dark();
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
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
    extensions: [colors],
  );
}

ThemeData buildLightTheme() {
  final colors = AppColors.light();
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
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
    extensions: [colors],
  );
}
