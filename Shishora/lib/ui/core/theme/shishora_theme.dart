import 'package:material_ui/material_ui.dart';

/// Brand palette and Material theme tokens for Shishora.
///
/// Built around a dark navy blue canvas, deep purple surfaces,
/// warm orange action accents, and crisp white typography.
abstract final class ShishoraColors {
  static const Color navyBackground = Color(0xFF0A0F1F);
  static const Color navySurface = Color(0xFF10162B);
  static const Color deepPurple = Color(0xFF1C1536);
  static const Color purpleSurface = Color(0xFF231A42);
  static const Color purpleElevated = Color(0xFF2D2254);
  static const Color purpleBorder = Color(0xFF3D2E6F);

  static const Color orange = Color(0xFFF97316);
  static const Color orangeBright = Color(0xFFFF8E3C);
  static const Color orangeSoft = Color(0x33F97316);

  static const Color white = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFD0CAE6);
  static const Color textMuted = Color(0xFF948BB8);

  // Semantic statuses
  static const Color pending = Color(0xFFF59E0B);
  static const Color verified = Color(0xFF38BDF8);
  static const Color found = Color(0xFF10B981);
  static const Color closed = Color(0xFF94A3B8);
  static const Color urgent = Color(0xFFFB7185);
  static const Color foundChildTeal = Color(0xFF2DD4BF);
}

abstract final class ShishoraTheme {
  static ThemeData buildDarkTheme() {
    const colorScheme = ColorScheme.dark(
      primary: ShishoraColors.orange,
      onPrimary: ShishoraColors.white,
      secondary: ShishoraColors.orangeBright,
      onSecondary: ShishoraColors.navyBackground,
      surface: ShishoraColors.purpleSurface,
      onSurface: ShishoraColors.white,
      error: ShishoraColors.urgent,
      onError: ShishoraColors.white,
      outline: ShishoraColors.purpleBorder,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: ShishoraColors.navyBackground,
      canvasColor: ShishoraColors.navyBackground,
      cardTheme: CardThemeData(
        color: ShishoraColors.deepPurple,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: ShishoraColors.purpleBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: ShishoraColors.navyBackground,
        foregroundColor: ShishoraColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          fontSize: 30,
          fontWeight: FontWeight.w800,
          color: ShishoraColors.white,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        headlineMedium: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w800,
          color: ShishoraColors.white,
          letterSpacing: -0.4,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: ShishoraColors.white,
          letterSpacing: -0.2,
        ),
        titleLarge: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: ShishoraColors.white,
        ),
        titleMedium: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: ShishoraColors.white,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w400,
          color: ShishoraColors.textSecondary,
          height: 1.45,
        ),
        bodyMedium: TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w400,
          color: ShishoraColors.textSecondary,
          height: 1.4,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: ShishoraColors.textMuted,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: ShishoraColors.white,
          letterSpacing: 0.1,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ShishoraColors.purpleSurface,
        hintStyle: const TextStyle(color: ShishoraColors.textMuted),
        labelStyle: const TextStyle(color: ShishoraColors.textSecondary),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ShishoraColors.purpleBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ShishoraColors.purpleBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ShishoraColors.orange, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: ShishoraColors.urgent),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: ShishoraColors.orange,
          foregroundColor: ShishoraColors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ShishoraColors.white,
          side: const BorderSide(color: ShishoraColors.purpleBorder, width: 1.2),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: ShishoraColors.purpleSurface,
        selectedColor: ShishoraColors.orange,
        labelStyle: const TextStyle(
          color: ShishoraColors.textSecondary,
          fontWeight: FontWeight.w600,
          fontSize: 12.5,
        ),
        secondaryLabelStyle: const TextStyle(
          color: ShishoraColors.white,
          fontWeight: FontWeight.w700,
          fontSize: 12.5,
        ),
        side: const BorderSide(color: ShishoraColors.purpleBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ShishoraColors.purpleElevated,
        contentTextStyle: const TextStyle(color: ShishoraColors.white),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: ShishoraColors.orange, width: 1),
        ),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: ShishoraColors.deepPurple,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
    );
  }
}
