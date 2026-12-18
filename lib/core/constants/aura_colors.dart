import 'package:flutter/material.dart';

/// Canonical luxury couture color palette and design tokens for Aura Wear.
class AuraColors {
  AuraColors._();

  // Signature Brand Palette
  static const Color warmIvory = Color(0xFFF8F4EE);
  static const Color champagneBeige = Color(0xFFE9DED2);
  static const Color mutedTaupe = Color(0xFFA88B78);
  static const Color deepBurgundy = Color(0xFF633C40);
  static const Color espressoCharcoal = Color(0xFF282522);
  static const Color champagneGold = Color(0xFFC4A591);

  // Material Surface Hierarchy & Semantic Tokens
  static const Color primary = deepBurgundy;
  static const Color onPrimary = warmIvory;
  static const Color primaryContainer = champagneBeige;
  static const Color onPrimaryContainer = Color(0xFF311216);

  static const Color secondary = mutedTaupe;
  static const Color onSecondary = espressoCharcoal;
  static const Color secondaryContainer = Color(0xFFF7EFEA);
  static const Color onSecondaryContainer = Color(0xFF402C1E);

  static const Color surface = warmIvory;
  static const Color surfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF7EFEA);
  static const Color surfaceContainer = champagneBeige;
  static const Color surfaceContainerHigh = Color(0xFFDFD2C4);

  static const Color onSurface = espressoCharcoal;
  static const Color onSurfaceVariant = Color(0xFF594232);
  // WCAG AA-compliant muted taupe for small text & hints on #F8F4EE / #FFFFFF
  static const Color mutedTaupeText = Color(0xFF735A4A);
  static const Color outline = Color(0xFF8D7260);
  static const Color outlineVariant = Color(0xFFD4C2C3);

  static const Color error = Color(0xFF93000A);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color success = Color(0xFF2F4D3A);
  static const Color onSuccess = Color(0xFFFFFFFF);
}

/// Consistent spacing scale based on an 8px rhythm.
class AuraSpacing {
  AuraSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 20;
  static const double xl = 32;
  static const double section = 40;
  static const double pageMargin = 20;
}

/// Editorial radius system pairing soft rounded frames with pill CTAs.
class AuraRadii {
  AuraRadii._();

  static const double sm = 8;
  static const double card = 16;
  static const double md = 20;
  static const double lg = 24;
  static const double xl = 32;
  static const double pill = 9999;
}

/// Ambient shadows matching Stitch silk-float and silk-card-depth elevation.
class AuraShadows {
  AuraShadows._();

  static List<BoxShadow> get silkFloat => [
        BoxShadow(
          color: AuraColors.espressoCharcoal.withValues(alpha: 0.14),
          blurRadius: 32,
          offset: const Offset(0, 14),
          spreadRadius: -10,
        ),
        BoxShadow(
          color: AuraColors.mutedTaupe.withValues(alpha: 0.18),
          blurRadius: 12,
          offset: const Offset(0, 4),
          spreadRadius: -4,
        ),
      ];

  static List<BoxShadow> get silkCardDepth => [
        BoxShadow(
          color: AuraColors.espressoCharcoal.withValues(alpha: 0.08),
          blurRadius: 24,
          offset: const Offset(0, 10),
          spreadRadius: -8,
        ),
      ];
}
