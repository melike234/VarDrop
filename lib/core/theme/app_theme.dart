// [TASARIM SİSTEMİ (INDYX SADE)] — Sıcak krem zemin, saf beyaz kartlar ve koyu yeşil/siyah net vurgular.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// VarDrop Sade Editoryal (Indyx ilhamlı) tasarım token'ları.
/// Göz yormayan sıcak krem zemin, saf beyaz kartlar ve koyu orman yeşili/kömür vurgular.
class AppColors {
  const AppColors._();

  static const Color background = Color(0xFFF7F5F0);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceTile = Color(0xFFFFFFFF);
  static const Color surfaceWarm = Color(0xFFEFECE5);

  static const Color inkPrimary = Color(0xFF1C1C1C);
  static const Color inkSecondary = Color(0xFF6E6A63);

  static const Color brandForest = Color(0xFF1B3B36);
  static const Color brandSand = Color(0xFFC5BBB0);
  static const Color brandSandSoft = Color(0xFFEAE4D8);

  // Geriye dönük uyumlu sakin token eşlemeleri (neon yok, yüksek kontrast korunur).
  static const Color brandLime = brandSandSoft;
  static const Color brandLavender = brandForest;
  static const Color brandLavenderSoft = Color(0xFFEDE8DF);
  static const Color actionBlue = brandForest;
  static const Color actionIndigo = Color(0xFF2F4F4A);

  static const Color borderHairline = Color(0xFFE6E1D6);
  static const Color like = Color(0xFFB8332A);
  static const Color success = Color(0xFF1B5E3F);
  static const Color successSoft = Color(0xFFE4F0E8);
  static const Color warning = Color(0xFFA66321);
  static const Color error = Color(0xFFB3261E);
  static const Color errorSoft = Color(0xFFF9E6E5);

  static const List<Color> chartPalette = [
    Color(0xFF1B3B36),
    Color(0xFFB58454),
    Color(0xFF6B4C3B),
    Color(0xFF4E709D),
    Color(0xFF5B6748),
    Color(0xFFC5BBB0),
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
        onPrimary: AppColors.surfaceCard,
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
          foregroundColor: AppColors.surfaceCard,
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
