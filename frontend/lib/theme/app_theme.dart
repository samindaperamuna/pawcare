import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Primary orange palette
  static const Color orange = Color(0xFFFF6B35);
  static const Color orangeMid = Color(0xFFFF8C5A);
  static const Color orangeLight = Color(0xFFFFEEE6);
  static const Color orangePale = Color(0xFFFFF7F3);

  // Yellow palette
  static const Color yellow = Color(0xFFFFCA3A);
  static const Color yellowMid = Color(0xFFFFD966);
  static const Color yellowLight = Color(0xFFFFF8DC);

  // Neutral
  static const Color cream = Color(0xFFFDF6EE);
  static const Color white = Color(0xFFFFFFFF);

  // Text
  static const Color textDark = Color(0xFF2E1A00);
  static const Color textMid = Color(0xFF6B4226);
  static const Color textLight = Color(0xFFB07A55);

  // Semantic
  static const Color green = Color(0xFF22C55E);
  static const Color greenLight = Color(0xFFE8F9EE);
  static const Color red = Color(0xFFE84545);
  static const Color redLight = Color(0xFFFFEEEE);

  // Nav border
  static const Color navBorder = Color(0xFFFFE0CC);

  static const LinearGradient orangeGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [orange, orangeMid],
  );

  static const LinearGradient yellowGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [yellow, yellowMid],
  );

  static const LinearGradient bannerGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [yellow, orange],
  );

  static const LinearGradient profileGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [orange, yellow],
  );
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.orange,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: AppColors.cream,
      textTheme: GoogleFonts.nunitoTextTheme().copyWith(
        displayLarge: GoogleFonts.nunito(
          fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.textDark),
        displayMedium: GoogleFonts.nunito(
          fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textDark),
        titleLarge: GoogleFonts.nunito(
          fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.textDark),
        titleMedium: GoogleFonts.nunito(
          fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textDark),
        bodyLarge: GoogleFonts.nunito(
          fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMid),
        bodyMedium: GoogleFonts.nunito(
          fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textMid),
        labelSmall: GoogleFonts.nunito(
          fontSize: 10, fontWeight: FontWeight.w700, color: AppColors.textLight),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: GoogleFonts.nunito(
          fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.white),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.orange,
        unselectedItemColor: AppColors.textLight,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}
