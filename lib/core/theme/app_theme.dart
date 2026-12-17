import 'package:flutter/material.dart';
import '../theme/design_system.dart';

class AppTheme {
  AppTheme._();

  static bool _isBright(Color c) =>
      ThemeData.estimateBrightnessForColor(c) == Brightness.light;

  static ThemeData light(Color seed) {
    // Los acentos claros se oscurecen para que se lean sobre blanco.
    final primary = _isBright(seed)
        ? Color.lerp(seed, Colors.black, 0.4)!
        : seed;
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.light,
      primary: primary,
      onPrimary: Colors.white,
    );
    return _build(scheme, Brightness.light, const Color(0xFFF5F7FA));
  }

  static ThemeData dark(Color seed) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
      surface: VyroDesign.vyroDarkSurface,
      primary: seed,
      onPrimary: _isBright(seed) ? VyroDesign.vyroBlack : Colors.white,
    );
    return _build(scheme, Brightness.dark, VyroDesign.vyroBlack);
  }

  static ThemeData _build(
    ColorScheme scheme,
    Brightness brightness,
    Color scaffoldBg,
  ) {
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scaffoldBg,
      fontFamily: VyroDesign.fontPrimary,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        foregroundColor: scheme.onSurface,
        titleTextStyle: const TextStyle(
          fontSize: VyroDesign.textLarge,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.5,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: brightness == Brightness.dark
            ? VyroDesign.vyroCardDark
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VyroDesign.radiusLg),
          side: BorderSide(
            color: scheme.outlineVariant.withValues(
              alpha: brightness == Brightness.dark ? 0.3 : 0.45,
            ),
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.dark
            ? VyroDesign.vyroCardDark
            : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
          borderSide: BorderSide(color: scheme.primary, width: 1.6),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        labelStyle: TextStyle(
          color: scheme.onSurfaceVariant,
          fontSize: VyroDesign.textSmall,
        ),
        hintStyle: TextStyle(
          color: scheme.onSurfaceVariant.withValues(alpha: 0.5),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          elevation: 1,
          shadowColor: scheme.primary.withValues(alpha: 0.22),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(56),
          shape: const StadiumBorder(),
          side: BorderSide(color: scheme.primary),
          overlayColor: scheme.primary.withValues(alpha: 0.08),
          textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: scheme.primary,
          overlayColor: scheme.primary.withValues(alpha: 0.08),
          textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: scheme.primary,
          overlayColor: scheme.primary.withValues(alpha: 0.1),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 76,
        elevation: 0,
        backgroundColor: brightness == Brightness.dark
            ? VyroDesign.vyroDarkSurface
            : Colors.white,
        indicatorColor: scheme.primaryContainer,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 11,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            color: selected ? scheme.primary : scheme.onSurfaceVariant,
          );
        }),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return null;
        }),
        checkColor: WidgetStateProperty.all(scheme.onPrimary),
        side: BorderSide(color: scheme.outlineVariant),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return scheme.onSurfaceVariant;
        }),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return scheme.primary;
          return null;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return scheme.primary.withValues(alpha: 0.4);
          }
          return scheme.surfaceContainerHighest.withValues(alpha: 0.5);
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: scheme.primary,
        linearTrackColor: scheme.primary.withValues(alpha: 0.15),
        circularTrackColor: scheme.primary.withValues(alpha: 0.15),
      ),
      chipTheme: const ChipThemeData(shape: StadiumBorder()),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(
          alpha: brightness == Brightness.dark ? 0.3 : 0.15,
        ),
        thickness: 1,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: brightness == Brightness.dark
            ? VyroDesign.vyroDarkSurface
            : Colors.white,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(VyroDesign.radiusXl),
          ),
        ),
        modalBackgroundColor: brightness == Brightness.dark
            ? VyroDesign.vyroDarkSurface
            : Colors.white,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: brightness == Brightness.dark
            ? VyroDesign.vyroDarkSurface
            : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VyroDesign.radiusXl),
        ),
        titleTextStyle: const TextStyle(
          fontSize: VyroDesign.textTitle,
          fontWeight: FontWeight.w800,
        ),
        contentTextStyle: const TextStyle(
          fontSize: VyroDesign.textBody,
          height: 1.5,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: scheme.onPrimary,
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicator: BoxDecoration(
          gradient: LinearGradient(
            colors: [scheme.primary, scheme.primary.withValues(alpha: 0.6)],
          ),
          borderRadius: BorderRadius.circular(VyroDesign.radiusMd),
        ),
        labelStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13),
        unselectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VyroDesign.radiusFull),
        ),
        elevation: 4,
      ),
    );
  }
}
