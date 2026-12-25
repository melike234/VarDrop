// P-0.1 · [TASARIM SİSTEMİ (PASTEL ROSE & CREME)] — İnci krem zemin, saf beyaz kartlar ve zarif pastel gül vurgular.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// VarDrop Pastel Rose & Creme editoryal tasarım token'ları.
/// Yumuşak krem zemin, pürüzsüz beyaz kartlar, zarif pastel gül ve şampanya/lila dokunuşlar.
class AppColors {
  const AppColors._();

  static const Color background = Color(0xFFFFFBF8);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceTile = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFFDEFF2);

  static const Color inkPrimary = Color(0xFF462E35);
  static const Color inkSecondary = Color(0xFF8F727A);

  static const Color brandForest = Color(0xFFF0AAB9);
  static const Color brandSand = Color(0xFFF4CCD6);
  static const Color brandSandSoft = Color(0xFFFCE6EB);

  // Geriye dönük uyumlu Pastel Rose & Creme token eşlemeleri.
  static const Color brandLime = brandSandSoft;
  static const Color brandLavender = Color(0xFFDCC9EC);
  static const Color brandLavenderSoft = Color(0xFFF4ECFA);
  static const Color actionBlue = brandForest;
  static const Color actionIndigo = Color(0xFFD9879C);

  static const Color borderHairline = Color(0xFFF1E0E4);
  static const Color like = Color(0xFFEB7D99);
  static const Color success = Color(0xFF569E7E);
  static const Color successSoft = Color(0xFFEAF6F0);
  static const Color warning = Color(0xFFD79B5E);
  static const Color error = Color(0xFFD86C78);
  static const Color errorSoft = Color(0xFFFCEEEF);

  static const List<Color> chartPalette = [
    Color(0xFFF0AAB9),
    Color(0xFFDCC9EC),
    Color(0xFFF5C9AE),
    Color(0xFFB8DAC8),
    Color(0xFFD9879C),
    Color(0xFFE3CBD0),
  ];
}

/// VarDrop Sade Editoryal Material 3 tema ve tipografi (Manrope + Fraunces + Space Mono).
class AppTheme {
  const AppTheme._();

  static TextStyle displaySerif({
    double fontSize = 30,
    Color color = AppColors.inkPrimary,
    FontWeight fontWeight = FontWeight.w400,
    double letterSpacing = 0.0,
  }) {
    return GoogleFonts.fraunces(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.15,
      letterSpacing: letterSpacing,
    );
  }

  static TextStyle telemetryMono({
    double fontSize = 12.5,
    Color color = AppColors.inkPrimary,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return GoogleFonts.spaceMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
    );
  }

  static ThemeData get lightTheme {
    final manrope = GoogleFonts.manrope();
    return ThemeData(
      useMaterial3: true,
      fontFamily: manrope.fontFamily,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.brandForest,
        onPrimary: AppColors.inkPrimary,
        secondary: AppColors.brandSand,
        onSecondary: AppColors.inkPrimary,
        tertiary: AppColors.brandSandSoft,
        onTertiary: AppColors.inkPrimary,
        surface: AppColors.surfaceCard,
        onSurface: AppColors.inkPrimary,
        error: AppColors.error,
        onError: AppColors.surfaceCard,
      ),
      textTheme: TextTheme(
        headlineMedium: GoogleFonts.manrope(
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: AppColors.inkPrimary,
          letterSpacing: -0.3,
        ),
        titleMedium: GoogleFonts.manrope(
          fontSize: 15.5,
          fontWeight: FontWeight.w600,
          color: AppColors.inkPrimary,
        ),
        bodyLarge: GoogleFonts.manrope(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: AppColors.inkPrimary,
        ),
        bodyMedium: GoogleFonts.manrope(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.inkPrimary,
        ),
        labelMedium: GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.inkSecondary,
        ),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.manrope(
          fontSize: 16.5,
          fontWeight: FontWeight.w600,
          color: AppColors.inkPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.surfaceCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.borderHairline),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: AppColors.borderHairline,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surfaceCard,
        hintStyle: GoogleFonts.manrope(
          fontSize: 14,
          color: AppColors.inkSecondary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderHairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.borderHairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.brandForest, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandForest,
          foregroundColor: AppColors.inkPrimary,
          disabledBackgroundColor: AppColors.surfaceWarm,
          disabledForegroundColor: AppColors.inkSecondary,
          elevation: 0,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.inkPrimary,
          backgroundColor: AppColors.surfaceCard,
          side: const BorderSide(color: AppColors.borderHairline),
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.inkPrimary,
        contentTextStyle: GoogleFonts.manrope(
          color: AppColors.surfaceCard,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
