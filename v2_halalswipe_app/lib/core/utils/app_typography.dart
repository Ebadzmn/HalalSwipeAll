import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Official HalalSwipe Typography System
/// Playfair Display: Brand / Logo / Premium Display Font
/// Inter: Main HalalSwipe App Interface Font
class AppTypography {
  AppTypography._();

  // 1. Brand / Premium Display (Playfair Display)
  static TextStyle wordmark({
    Color color = AppColors.rosePink,
    double fontSize = 28,
    FontWeight fontWeight = FontWeight.w600,
    double letterSpacing = -0.5,
  }) {
    return GoogleFonts.playfairDisplay(
      textStyle: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        letterSpacing: letterSpacing,
      ),
    );
  }

  static TextStyle displayHeading({
    Color color = AppColors.darkText,
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w600,
  }) {
    return GoogleFonts.playfairDisplay(
      textStyle: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: fontWeight,
        height: 1.25,
      ),
    );
  }

  // 2. Functional App Interface (Inter)
  static TextStyle screenTitle({
    Color color = AppColors.darkText,
    double fontSize = 22,
  }) {
    return GoogleFonts.inter(
      textStyle: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w600, // Inter SemiBold 600
        height: 1.3,
      ),
    );
  }

  static TextStyle cardTitle({
    Color color = AppColors.darkText,
    double fontSize = 18,
  }) {
    return GoogleFonts.inter(
      textStyle: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w600, // Inter SemiBold 600
      ),
    );
  }

  static TextStyle button({
    Color color = AppColors.white,
    double fontSize = 16,
  }) {
    return GoogleFonts.inter(
      textStyle: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w600, // Inter SemiBold 600
        letterSpacing: 0.2,
      ),
    );
  }

  static TextStyle navigation({
    Color color = AppColors.darkText,
    double fontSize = 14,
    bool isSelected = false,
  }) {
    return GoogleFonts.inter(
      textStyle: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, // Inter Medium / SemiBold
      ),
    );
  }

  static TextStyle body({
    Color color = AppColors.darkText,
    double fontSize = 15,
    double height = 1.5,
  }) {
    return GoogleFonts.inter(
      textStyle: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w400, // Inter Regular 400
        height: height,
      ),
    );
  }

  static TextStyle helper({
    Color color = AppColors.mutedText,
    double fontSize = 13,
  }) {
    return GoogleFonts.inter(
      textStyle: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w400, // Inter Regular 400
      ),
    );
  }

  static TextStyle highlightNumber({
    Color color = AppColors.rosePink,
    double fontSize = 24,
  }) {
    return GoogleFonts.inter(
      textStyle: TextStyle(
        color: color,
        fontSize: fontSize,
        fontWeight: FontWeight.w700, // Inter Bold 700
      ),
    );
  }
}
