import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/aura_colors.dart';

/// Editorial typography and ThemeData for Aura Wear.
class AuraTheme {
  AuraTheme._();

  static TextStyle displayLg({Color color = AuraColors.onSurface, bool italic = false}) =>
      GoogleFonts.playfairDisplay(
        fontSize: 32,
        height: 1.12,
        letterSpacing: -0.25,
        fontWeight: FontWeight.w600,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        color: color,
      );

  static TextStyle headlineLg({Color color = AuraColors.onSurface, bool italic = false}) =>
      GoogleFonts.playfairDisplay(
        fontSize: 26,
        height: 1.23,
        letterSpacing: -0.15,
        fontWeight: FontWeight.w500,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        color: color,
      );

  static TextStyle headlineMd({Color color = AuraColors.onSurface, bool italic = false}) =>
      GoogleFonts.playfairDisplay(
        fontSize: 22,
        height: 1.27,
        fontWeight: FontWeight.w500,
        fontStyle: italic ? FontStyle.italic : FontStyle.normal,
        color: color,
      );

  static TextStyle titleLg({Color color = AuraColors.onSurface}) =>
      GoogleFonts.raleway(
        fontSize: 18,
        height: 1.33,
        letterSpacing: 0.1,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle titleMd({Color color = AuraColors.onSurface}) =>
      GoogleFonts.raleway(
        fontSize: 15,
        height: 1.33,
        letterSpacing: 0.15,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle bodyLg({Color color = AuraColors.onSurface}) =>
      GoogleFonts.raleway(
        fontSize: 16,
        height: 1.5,
        letterSpacing: 0.15,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle bodyMd({Color color = AuraColors.onSurfaceVariant}) =>
      GoogleFonts.raleway(
        fontSize: 14,
        height: 1.43,
        letterSpacing: 0.2,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle labelLg({Color color = AuraColors.onSurface}) =>
      GoogleFonts.raleway(
        fontSize: 13,
        height: 1.23,
        letterSpacing: 0.8,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle labelSm({Color color = AuraColors.mutedTaupeText}) =>
      GoogleFonts.raleway(
        fontSize: 11,
        height: 1.27,
        letterSpacing: 0.6,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle monoMd({Color color = AuraColors.onSurface, FontWeight weight = FontWeight.w500, double size = 13}) =>
      GoogleFonts.splineSansMono(
        fontSize: size,
        height: 1.38,
        fontWeight: weight,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: color,
      );

  static ThemeData buildTheme() {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AuraColors.primary,
      onPrimary: AuraColors.onPrimary,
      primaryContainer: AuraColors.primaryContainer,
      onPrimaryContainer: AuraColors.onPrimaryContainer,
      secondary: AuraColors.secondary,
      onSecondary: AuraColors.onSecondary,
      secondaryContainer: AuraColors.secondaryContainer,
      onSecondaryContainer: AuraColors.onSecondaryContainer,
      error: AuraColors.error,
      onError: AuraColors.onError,
      surface: AuraColors.surface,
      onSurface: AuraColors.onSurface,
      onSurfaceVariant: AuraColors.onSurfaceVariant,
      outline: AuraColors.outline,
      outlineVariant: AuraColors.outlineVariant,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AuraColors.warmIvory,
      textTheme: TextTheme(
        displayLarge: displayLg(),
        headlineLarge: headlineLg(),
        headlineMedium: headlineMd(),
        titleLarge: titleLg(),
        titleMedium: titleMd(),
        bodyLarge: bodyLg(),
        bodyMedium: bodyMd(),
        labelLarge: labelLg(),
        labelSmall: labelSm(),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: AuraColors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AuraColors.surfaceContainerLowest,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AuraRadii.card),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AuraColors.surfaceContainerLowest,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        labelStyle: labelSm(color: AuraColors.onSurfaceVariant),
        hintStyle: bodyMd(color: AuraColors.mutedTaupeText),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuraRadii.sm),
          borderSide: BorderSide(color: AuraColors.champagneGold.withValues(alpha: 0.4)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuraRadii.sm),
          borderSide: BorderSide(color: AuraColors.champagneGold.withValues(alpha: 0.4)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuraRadii.sm),
          borderSide: const BorderSide(color: AuraColors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AuraRadii.sm),
          borderSide: const BorderSide(color: AuraColors.error, width: 1.2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: AuraColors.primary,
          foregroundColor: AuraColors.onPrimary,
          minimumSize: const Size(48, 52),
          shape: const StadiumBorder(),
          textStyle: labelLg(color: AuraColors.onPrimary),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AuraColors.primary,
          minimumSize: const Size(48, 50),
          side: BorderSide(color: AuraColors.primary.withValues(alpha: 0.35)),
          shape: const StadiumBorder(),
          textStyle: labelLg(color: AuraColors.primary),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AuraColors.espressoCharcoal,
        contentTextStyle: bodyMd(color: AuraColors.warmIvory),
        behavior: SnackBarBehavior.floating,
        shape: const StadiumBorder(),
      ),
    );
  }
}
