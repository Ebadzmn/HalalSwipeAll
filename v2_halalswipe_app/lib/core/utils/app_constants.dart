import 'package:flutter/material.dart';
import 'app_colors.dart';

class AppConstants {
  AppConstants._();

  // App Meta
  static const String appName = 'HalalSwipe';
  static const String appTagline = 'Find your righteous partner with halal intentions';
  static const String appVersion = '1.0.0';

  // Animation Durations
  static const Duration splashDuration = Duration(seconds: 2);
  static const Duration animationDuration = Duration(milliseconds: 300);

  // App Colors mapped to official palette
  static const Color primaryBurgundy = AppColors.primaryBurgundy;
  static const Color deepBurgundy = AppColors.deepBurgundy;
  static const Color rosePink = AppColors.rosePink;
  static const Color brightPink = AppColors.brightPink;
  static const Color warmCream = AppColors.warmCream;
  static const Color softBlush = AppColors.softBlush;
  static const Color darkText = AppColors.darkText;
  static const Color mutedText = AppColors.mutedText;

  // Standard Spacings & Layout
  static const double defaultPadding = 16.0;
  static const double cardPadding = 20.0;
  static const double defaultRadius = 14.0;
  static const double cardRadius = 24.0;
  static const double buttonHeight = 52.0;
}
