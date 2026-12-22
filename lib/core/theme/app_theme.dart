// [TASARIM SİSTEMİ (WHERING)] — Uygulamanın renk paleti, yazı tipleri ve kart stilleri.
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Whering bire bir tasarım token'ları.
/// Tüm renkler tek merkezden yönetilir; gerektiğinde tek yerden kolayca değiştirilebilir.
/// Referans: pdd/01-core/05-ui-ux-design-system.md
class AppColors {
  const AppColors._();

  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceTile = Color(0xFFF5F5F5);
  static const Color inkPrimary = Color(0xFF242424);
  static const Color inkSecondary = Color(0xFF6E6E77);

  static const Color brandLime = Color(0xFFC8FF00);
  static const Color brandLavender = Color(0xFFA891EA);
  static const Color brandLavenderSoft = Color(0xFFE3D8FF);
  static const Color actionBlue = Color(0xFF00AEFF);
  static const Color actionIndigo = Color(0xFF5E548E);

  static const Color borderHairline = Color(0xFFEAEAEA);
  static const Color like = Color(0xFFE11D48);
  static const Color success = Color(0xFF15803D);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFD97706);
  static const Color error = Color(0xFFDC2626);
  static const Color errorSoft = Color(0xFFFEE2E2);

  static const List<Color> chartPalette = [
    Color(0xFFF28C38),
    brandLime,
    Color(0xFFF46AC2),
    Color(0xFF00B4F0),
    brandLavender,
    Color(0xFFD9D9D9),
  ];
}

/// Whering ilhamlı Material 3 tema ve tipografi (Manrope + Fraunces + Space Mono).
class AppTheme {
  const AppTheme._();

  static TextStyle displaySerif({
    double fontSize = 32,
    Color color = AppColors.inkPrimary,
    FontWeight fontWeight = FontWeight.w400,
  }) {
    return GoogleFonts.fraunces(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: 1.15,
    );
  }

  static TextStyle telemetryMono({
    double fontSize = 13,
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
        primary: AppColors.inkPrimary,
        onPrimary: AppColors.background,
        secondary: AppColors.brandLavender,
        onSecondary: AppColors.inkPrimary,
        tertiary: AppColors.brandLime,
        onTertiary: AppColors.inkPrimary,
        surface: AppColors.background,
        onSurface: AppColors.inkPrimary,
        error: AppColors.error,
        onError: AppColors.background,
      ),
      textTheme: TextTheme(
        headlineMedium: GoogleFonts.manrope(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: AppColors.inkPrimary,
          letterSpacing: -0.3,
        ),
        titleMedium: GoogleFonts.manrope(
          fontSize: 16,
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
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: AppColors.inkPrimary,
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
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.inkPrimary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.brandLime,
          foregroundColor: AppColors.inkPrimary,
          disabledBackgroundColor: AppColors.surfaceTile,
          disabledForegroundColor: AppColors.inkSecondary,
          elevation: 0,
          minimumSize: const Size.fromHeight(52),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.manrope(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.inkPrimary,
          side: const BorderSide(color: AppColors.borderHairline),
          minimumSize: const Size.fromHeight(48),
          shape: const StadiumBorder(),
          textStyle: GoogleFonts.manrope(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: AppColors.inkPrimary,
        contentTextStyle: GoogleFonts.manrope(
          color: AppColors.background,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }
}
