import 'package:flutter/material.dart';

/// Centralized color definitions for the app, provided as a [ThemeExtension]
/// so they automatically switch between light and dark mode.
class AppColors extends ThemeExtension<AppColors> {
  // ── Backgrounds ──
  final Color scaffoldBackground;
  final Color cardBackground;
  final Color headerBackground;
  final Color navBarBackground;
  final Color inputFieldBackground;
  final Color selectedCardBackground;
  final Color dialogBackground;

  // ── Login gradient ──
  final Color loginGradientTop;
  final Color loginGradientBottom;

  // ── Text ──
  final Color textPrimary;
  final Color textSecondary;
  final Color textTertiary;

  // ── Accents ──
  final Color accentPink;
  final Color buttonPink;
  final Color buttonBlue;
  final Color linkCyan;
  final Color alertBlue;
  final Color progressIndicator;

  // ── Misc UI ──
  final Color selectedBorder;
  final Color inputBorder;
  final Color toggleThumb;
  final Color medicationBubble;
  final Color chipBackground;

  const AppColors({
    required this.scaffoldBackground,
    required this.cardBackground,
    required this.headerBackground,
    required this.navBarBackground,
    required this.inputFieldBackground,
    required this.selectedCardBackground,
    required this.dialogBackground,
    required this.loginGradientTop,
    required this.loginGradientBottom,
    required this.textPrimary,
    required this.textSecondary,
    required this.textTertiary,
    required this.accentPink,
    required this.buttonPink,
    required this.buttonBlue,
    required this.linkCyan,
    required this.alertBlue,
    required this.progressIndicator,
    required this.selectedBorder,
    required this.inputBorder,
    required this.toggleThumb,
    required this.medicationBubble,
    required this.chipBackground,
  });

  /// Convenience accessor from any [BuildContext].
  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>()!;
  }

  // ─────────────────────────── Dark palette ───────────────────────────

  factory AppColors.dark() => const AppColors(
        scaffoldBackground: Color(0xFF121212),
        cardBackground: Color(0xFF1E1E1E),
        headerBackground: Color(0xFF1E1E1E),
        navBarBackground: Color(0xFF1E1E1E),
        inputFieldBackground: Color(0xFF2B2C32),
        selectedCardBackground: Color(0xFF1F2633),
        dialogBackground: Color(0xFF1E1E1E),
        loginGradientTop: Color(0xFF1A1A2E),
        loginGradientBottom: Color(0xFF0F0F1E),
        textPrimary: Colors.white,
        textSecondary: Colors.white70,
        textTertiary: Colors.white54,
        accentPink: Color(0xFFFF4FD8),
        buttonPink: Color(0xFFFFC1E5),
        buttonBlue: Color(0xFF8EC3FF),
        linkCyan: Color(0xFF4FC3F7),
        alertBlue: Color(0xFF4D6BFF),
        progressIndicator: Color(0xFF5DD3F3),
        selectedBorder: Color(0xFF4D6BFF),
        inputBorder: Color(0xFF2B2C32),
        toggleThumb: Color(0xFFFFC1E5),
        medicationBubble: Color(0xFF476B8E),
        chipBackground: Color(0xFF30313A),
      );

  // ─────────────────────────── Light palette ──────────────────────────

  factory AppColors.light() => const AppColors(
        scaffoldBackground: Color(0xFFF5F5F7),
        cardBackground: Colors.white,
        headerBackground: Colors.white,
        navBarBackground: Colors.white,
        inputFieldBackground: Color(0xFFEEEEF2),
        selectedCardBackground: Color(0xFFEDF2FF),
        dialogBackground: Colors.white,
        loginGradientTop: Color(0xFFF0E6FF),
        loginGradientBottom: Color(0xFFE0F0FF),
        textPrimary: Color(0xFF1A1A2E),
        textSecondary: Color(0xFF5A5A6E),
        textTertiary: Color(0xFF8A8A9E),
        accentPink: Color(0xFFE8389C),
        buttonPink: Color(0xFFFFC1E5),
        buttonBlue: Color(0xFF6BAEFF),
        linkCyan: Color(0xFF0288D1),
        alertBlue: Color(0xFF4D6BFF),
        progressIndicator: Color(0xFF0288D1),
        selectedBorder: Color(0xFF4D6BFF),
        inputBorder: Color(0xFFD0D0D8),
        toggleThumb: Color(0xFFE8389C),
        medicationBubble: Color(0xFFB8D4FF),
        chipBackground: Color(0xFFE8E8ED),
      );

  // ─────────────────────────── ThemeExtension ─────────────────────────

  @override
  AppColors copyWith({
    Color? scaffoldBackground,
    Color? cardBackground,
    Color? headerBackground,
    Color? navBarBackground,
    Color? inputFieldBackground,
    Color? selectedCardBackground,
    Color? dialogBackground,
    Color? loginGradientTop,
    Color? loginGradientBottom,
    Color? textPrimary,
    Color? textSecondary,
    Color? textTertiary,
    Color? accentPink,
    Color? buttonPink,
    Color? buttonBlue,
    Color? linkCyan,
    Color? alertBlue,
    Color? progressIndicator,
    Color? selectedBorder,
    Color? inputBorder,
    Color? toggleThumb,
    Color? medicationBubble,
    Color? chipBackground,
  }) {
    return AppColors(
      scaffoldBackground: scaffoldBackground ?? this.scaffoldBackground,
      cardBackground: cardBackground ?? this.cardBackground,
      headerBackground: headerBackground ?? this.headerBackground,
      navBarBackground: navBarBackground ?? this.navBarBackground,
      inputFieldBackground: inputFieldBackground ?? this.inputFieldBackground,
      selectedCardBackground: selectedCardBackground ?? this.selectedCardBackground,
      dialogBackground: dialogBackground ?? this.dialogBackground,
      loginGradientTop: loginGradientTop ?? this.loginGradientTop,
      loginGradientBottom: loginGradientBottom ?? this.loginGradientBottom,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textTertiary: textTertiary ?? this.textTertiary,
      accentPink: accentPink ?? this.accentPink,
      buttonPink: buttonPink ?? this.buttonPink,
      buttonBlue: buttonBlue ?? this.buttonBlue,
      linkCyan: linkCyan ?? this.linkCyan,
      alertBlue: alertBlue ?? this.alertBlue,
      progressIndicator: progressIndicator ?? this.progressIndicator,
      selectedBorder: selectedBorder ?? this.selectedBorder,
      inputBorder: inputBorder ?? this.inputBorder,
      toggleThumb: toggleThumb ?? this.toggleThumb,
      medicationBubble: medicationBubble ?? this.medicationBubble,
      chipBackground: chipBackground ?? this.chipBackground,
    );
  }

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      scaffoldBackground: Color.lerp(scaffoldBackground, other.scaffoldBackground, t)!,
      cardBackground: Color.lerp(cardBackground, other.cardBackground, t)!,
      headerBackground: Color.lerp(headerBackground, other.headerBackground, t)!,
      navBarBackground: Color.lerp(navBarBackground, other.navBarBackground, t)!,
      inputFieldBackground: Color.lerp(inputFieldBackground, other.inputFieldBackground, t)!,
      selectedCardBackground: Color.lerp(selectedCardBackground, other.selectedCardBackground, t)!,
      dialogBackground: Color.lerp(dialogBackground, other.dialogBackground, t)!,
      loginGradientTop: Color.lerp(loginGradientTop, other.loginGradientTop, t)!,
      loginGradientBottom: Color.lerp(loginGradientBottom, other.loginGradientBottom, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textTertiary: Color.lerp(textTertiary, other.textTertiary, t)!,
      accentPink: Color.lerp(accentPink, other.accentPink, t)!,
      buttonPink: Color.lerp(buttonPink, other.buttonPink, t)!,
      buttonBlue: Color.lerp(buttonBlue, other.buttonBlue, t)!,
      linkCyan: Color.lerp(linkCyan, other.linkCyan, t)!,
      alertBlue: Color.lerp(alertBlue, other.alertBlue, t)!,
      progressIndicator: Color.lerp(progressIndicator, other.progressIndicator, t)!,
      selectedBorder: Color.lerp(selectedBorder, other.selectedBorder, t)!,
      inputBorder: Color.lerp(inputBorder, other.inputBorder, t)!,
      toggleThumb: Color.lerp(toggleThumb, other.toggleThumb, t)!,
      medicationBubble: Color.lerp(medicationBubble, other.medicationBubble, t)!,
      chipBackground: Color.lerp(chipBackground, other.chipBackground, t)!,
    );
  }
}
