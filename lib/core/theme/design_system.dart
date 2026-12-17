import 'package:flutter/material.dart';

/// ═════════════════════════════════════════════════════════════════════════════
/// SISTEMA DE DISEÑO VYRO — Identidad visual profesional
/// ═════════════════════════════════════════════════════════════════════════════

class VyroDesign {
  VyroDesign._();

  // ┌─────────────────────────────────────────────────────────────────────────┐
  // │ COLORES PRIMARIOS
  // └─────────────────────────────────────────────────────────────────────────┘
  static const Color vyroGreen = Color(0xFF35D39A); // Verde energético VYRO
  static const Color vyroGreenDark = Color(0xFF20B881);
  static const Color vyroBlack = Color(0xFF171C2E); // Fondo oscuro profundo
  static const Color vyroDarkSurface = Color(0xFF1E2438);
  static const Color vyroCardDark = Color(0xFF272E46);
  static const Color vyroWhite = Color(0xFFFFFFFF);
  static const Color vyroGray = Color(0xFF8E8E93);
  static const Color vyroGrayLight = Color(0xFF55555E);

  // Colores semánticos
  static const Color vyroSuccess = Color(0xFF34C759);
  static const Color vyroWarning = Color(0xFFFF9500);
  static const Color vyroError = Color(0xFFFF3B30);
  static const Color vyroInfo = Color(0xFF007AFF);

  // ┌─────────────────────────────────────────────────────────────────────────┐
  // │ TIPOGRAFÍA (nombres de familias, se aplican en ThemeData)
  // └─────────────────────────────────────────────────────────────────────────┘
  static const String fontPrimary = 'Roboto';
  static const String fontDisplay = 'Roboto';

  // ┌─────────────────────────────────────────────────────────────────────────┐
  // │ ESPACIADO (sistema de 8px)
  // └─────────────────────────────────────────────────────────────────────────┘
  static const double spaceXs = 4;
  static const double spaceS = 8;
  static const double spaceM = 12;
  static const double spaceL = 16;
  static const double spaceXl = 20;
  static const double spaceXxl = 24;
  static const double spaceXxxl = 32;

  // ┌─────────────────────────────────────────────────────────────────────────┐
  // │ BORDES Y RADIOS
  // └─────────────────────────────────────────────────────────────────────────┘
  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 20;
  static const double radiusXl = 24;
  static const double radiusFull = 999;

  // ┌─────────────────────────────────────────────────────────────────────────┐
  // │ SOMBRAS
  // └─────────────────────────────────────────────────────────────────────────┘
  static List<BoxShadow> shadowSm(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: (dark ? Colors.black : Colors.grey).withValues(alpha: 0.08),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ];
  }

  static List<BoxShadow> shadowMd(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: (dark ? Colors.black : Colors.grey).withValues(alpha: 0.12),
        blurRadius: 20,
        offset: const Offset(0, 8),
      ),
    ];
  }

  static List<BoxShadow> shadowLg(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: (dark ? Colors.black : Colors.grey).withValues(alpha: 0.16),
        blurRadius: 32,
        offset: const Offset(0, 16),
      ),
    ];
  }

  // ┌─────────────────────────────────────────────────────────────────────────┐
  // │ TAMAÑOS DE FUENTE
  // └─────────────────────────────────────────────────────────────────────────┘
  static const double textCaption = 10;
  static const double textSmall = 12;
  static const double textBody = 14;
  static const double textLarge = 16;
  static const double textTitle = 18;
  static const double textHeadline = 24;
  static const double textDisplay = 32;
  static const double textHero = 48;
}

extension VyroText on BuildContext {
  TextStyle get caption => const TextStyle(
    fontSize: VyroDesign.textCaption,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.4,
  );
  TextStyle get bodySmall => const TextStyle(
    fontSize: VyroDesign.textSmall,
    fontWeight: FontWeight.w400,
    height: 1.4,
  );
  TextStyle get body => const TextStyle(
    fontSize: VyroDesign.textBody,
    fontWeight: FontWeight.w400,
    height: 1.5,
  );
  TextStyle get bodyLarge => const TextStyle(
    fontSize: VyroDesign.textLarge,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );
  TextStyle get titleMedium => const TextStyle(
    fontSize: VyroDesign.textTitle,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );
  TextStyle get titleLarge => const TextStyle(
    fontSize: VyroDesign.textHeadline,
    fontWeight: FontWeight.w800,
    height: 1.2,
  );
  TextStyle get displayLarge => const TextStyle(
    fontSize: VyroDesign.textDisplay,
    fontWeight: FontWeight.w900,
    height: 1.1,
    letterSpacing: -0.5,
  );
  TextStyle get hero => const TextStyle(
    fontSize: VyroDesign.textHero,
    fontWeight: FontWeight.w900,
    height: 1.0,
    letterSpacing: -1,
  );
}
