import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../constants/app_colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        surface: AppColors.background,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.light().textTheme).copyWith(
        displayLarge: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.bold),
        displayMedium: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.bold),
        displaySmall: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.bold),
        headlineLarge: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.bold),
        headlineMedium: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.w600),
        headlineSmall: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.w600),
        titleLarge: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.w600),
        titleMedium: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.w500),
        titleSmall: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.w500),
        bodyLarge: GoogleFonts.poppins(color: AppColors.text),
        bodyMedium: GoogleFonts.poppins(color: AppColors.text),
        bodySmall: GoogleFonts.poppins(color: AppColors.textLight),
        labelLarge: GoogleFonts.poppins(color: AppColors.text, fontWeight: FontWeight.w500),
        labelMedium: GoogleFonts.poppins(color: AppColors.textLight, fontWeight: FontWeight.w400),
        labelSmall: GoogleFonts.poppins(color: AppColors.textLight, fontWeight: FontWeight.w400, fontSize: 10),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppColors.iconColor),
        titleTextStyle: TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 2,
        shadowColor: AppColors.cardShadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: EdgeInsets.zero,
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.secondary,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
    );
  }
}
