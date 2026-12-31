// P-0.1 & P-0.3 (0. Çekirdek Tasarım · 1. ve 3. Prompt) · [TASARIM SİSTEMİ (MİNİMALİST EDİTORYAL)] — Saf beyaz zemin, stüdyo grisi kutular, keskin siyah butonlar ve editoryal kırmızı vurgular.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// VarDrop Minimalist Editoryal tasarım token'ları.
/// Saf beyaz zemin, temiz stüdyo grisi ürün kutuları, keskin siyah tipografi/butonlar ve editoryal kırmızı vurgular.
class AppColors {
  const AppColors._();

  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceCard = Color(0xFFFFFFFF);
  static const Color surfaceTile = Color(0xFFF4F4F4);
  static const Color surfaceWarm = Color(0xFFF0F0F0);

  static const Color inkPrimary = Color(0xFF111111);
  static const Color inkSecondary = Color(0xFF6B6B6B);

  static const Color brandForest = Color(0xFF111111);
  static const Color brandSand = Color(0xFFD6D6D6);
  static const Color brandSandSoft = Color(0xFFF2F2F2);

  // Geriye dönük uyumlu Minimalist Editoryal token eşlemeleri.
  static const Color brandLime = brandSandSoft;
  static const Color brandLavender = Color(0xFF222222);
  static const Color brandLavenderSoft = Color(0xFFF4F4F4);
  static const Color actionBlue = brandForest;
  static const Color actionIndigo = Color(0xFFE50010);

  static const Color borderHairline = Color(0xFFE5E5E5);
  static const Color like = Color(0xFFE50010);
  static const Color success = Color(0xFF1B6E43);
  static const Color successSoft = Color(0xFFEAF5EE);
  static const Color warning = Color(0xFFB86E14);
  static const Color error = Color(0xFFE50010);
  static const Color errorSoft = Color(0xFFFDECEC);

  static const List<Color> chartPalette = [
    Color(0xFF111111),
    Color(0xFFE50010),
    Color(0xFF555555),
    Color(0xFF999999),
    Color(0xFFC8C8C8),
    Color(0xFF333333),
  ];
}

/// VarDrop Minimalist Editoryal Material 3 tema ve tipografi (Manrope + Fraunces + Space Mono).
class AppTheme {
  const AppTheme._();

  static TextStyle displaySerif({
    double fontSize = 30,
    Color color = AppColors.inkPrimary,
    FontWeight fontWeight = FontWeight.w500,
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
          borderRadius: BorderRadius.circular(6),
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
        fillColor: AppColors.surfaceTile,
        hintStyle: GoogleFonts.manrope(
          fontSize: 14,
          color: AppColors.inkSecondary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 13,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: AppColors.borderHairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: AppColors.borderHairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: AppColors.inkPrimary, width: 1.4),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: AppColors.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.inkPrimary,
          foregroundColor: AppColors.surfaceCard,
          disabledBackgroundColor: AppColors.surfaceWarm,
          disabledForegroundColor: AppColors.inkSecondary,
          elevation: 0,
          minimumSize: const Size.fromHeight(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
          textStyle: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.inkPrimary,
          backgroundColor: AppColors.surfaceCard,
          side: const BorderSide(color: AppColors.inkPrimary, width: 1),
          minimumSize: const Size.fromHeight(46),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      ),
    );
  }
}
