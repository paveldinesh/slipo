import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

TextTheme buildKeptoTextTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final baseTextColor = isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight;
  final mutedTextColor = isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight;

  return TextTheme(
    // Display & Headings: Roboto (Bold / SemiBold)
    displayLarge: GoogleFonts.roboto(fontSize: 32, fontWeight: FontWeight.bold, color: baseTextColor),
    displayMedium: GoogleFonts.roboto(fontSize: 28, fontWeight: FontWeight.bold, color: baseTextColor),
    headlineLarge: GoogleFonts.roboto(fontSize: 26, fontWeight: FontWeight.w700, color: baseTextColor),
    headlineMedium: GoogleFonts.roboto(fontSize: 20, fontWeight: FontWeight.w600, color: baseTextColor),
    titleLarge: GoogleFonts.roboto(fontSize: 18, fontWeight: FontWeight.w600, color: baseTextColor),
    titleMedium: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w600, color: baseTextColor),

    // Body & UI Readouts: Roboto (Medium / Regular)
    bodyLarge: GoogleFonts.roboto(fontSize: 16, fontWeight: FontWeight.w500, color: baseTextColor),
    bodyMedium: GoogleFonts.roboto(fontSize: 14, fontWeight: FontWeight.w400, color: baseTextColor),
    bodySmall: GoogleFonts.roboto(fontSize: 12, fontWeight: FontWeight.w400, color: baseTextColor.withValues(alpha: 0.65)),
    labelLarge: GoogleFonts.roboto(fontSize: 15, fontWeight: FontWeight.w600, color: baseTextColor),
    labelSmall: GoogleFonts.roboto(fontSize: 11, fontWeight: FontWeight.w500, color: mutedTextColor, letterSpacing: 0.5),
  );
}
