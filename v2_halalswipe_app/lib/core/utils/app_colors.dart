import 'package:flutter/material.dart';

/// Official HalalSwipe Visual Palette & Color Design Tokens
class AppColors {
  AppColors._();

  // 1. Official Brand Colors
  /// Main dark brand background; primary brand surfaces
  static const Color primaryBurgundy = Color(0xFF7A0F2B);

  /// Darker waves, shadows, depth and gradient areas
  static const Color deepBurgundy = Color(0xFF52091F);

  /// Primary buttons, selected states, heart/swipe logo, highlights
  static const Color rosePink = Color(0xFFD83B6A);

  /// Small gradient highlights and brighter accent details
  static const Color brightPink = Color(0xFFF05282);

  /// Primary light-mode background and light splash screen
  static const Color warmCream = Color(0xFFFFF9F7);

  /// Secondary light surfaces, cards and subtle background waves
  static const Color softBlush = Color(0xFFF8EDEF);

  /// Primary text on cream/light backgrounds
  static const Color darkText = Color(0xFF24181B);

  /// Secondary text, descriptions, metadata and helper labels
  static const Color mutedText = Color(0xFF62565A);

  // Additional helper utility colors
  static const Color white = Colors.white;
  static const Color transparent = Colors.transparent;
  static const Color error = Color(0xFFE53935);
  static const Color success = Color(0xFF10B981);
  static const Color borderLight = Color(0xFFEEDFE2);

  // Linear Gradients
  static const LinearGradient darkBurgundyGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primaryBurgundy, deepBurgundy],
  );

  static const LinearGradient pinkAccentGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [brightPink, rosePink],
  );

  static const LinearGradient lightCreamGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [warmCream, softBlush],
  );
}
