import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Figma Exact Gradients & Accents
  static const Color figmaIndigo = Color(0xFF7C70FF);
  static const Color figmaCyan = Color(0xFF00FFFF);
  static const Color figmaRoyalBlue = Color(0xFF182FB0);
  
  // Brand Blues
  static const Color primaryCyan = Color(0xFF00A3FF);
  static const Color primaryBlue = Color(0xFF1EA8F5);
  static const Color secondaryBlue = Color(0xFF0D6EFD);
  static const Color accentCyan = Color(0xFF38BDF8);
  static const Color facebookBlue = Color(0xFF007AFF);

  // Backgrounds & Surface (Figma Obsidian & Midnight)
  static const Color backgroundDark = Color(0xFF040714);
  static const Color backgroundCard = Color(0xFF0B132B);
  static const Color backgroundSurface = Color(0xFF111D3D);
  static const Color cardBorder = Color(0xFF1E2D52);
  static const Color inputBackground = Color(0xFFF1F3F7);

  // Text & Neutrals
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFF8E9BAE);
  static const Color textPlaceholder = Color(0xFF94A3B8);
  static const Color textDark = Color(0xFF1E293B);
  
  // Accents
  static const Color starGold = Color(0xFFFFB800);
  static const Color badgeRed = Color(0xFFFF3366);
}

class AppTheme {
  static ThemeData get darkTheme {
    final baseTextTheme = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);
    
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.backgroundDark,
      primaryColor: AppColors.primaryBlue,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primaryCyan,
        secondary: AppColors.figmaCyan,
        surface: AppColors.backgroundCard,
      ),
      textTheme: baseTextTheme.copyWith(
        displayLarge: GoogleFonts.inter(
          color: AppColors.textWhite,
          fontSize: 32,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: GoogleFonts.inter(
          color: AppColors.textWhite,
          fontSize: 24,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: GoogleFonts.inter(
          color: AppColors.textWhite,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: GoogleFonts.inter(
          color: AppColors.textWhite,
          fontSize: 16,
        ),
        bodyMedium: GoogleFonts.inter(
          color: AppColors.textMuted,
          fontSize: 14,
        ),
      ),
    );
  }
}
