import 'package:flutter/material.dart';

/// App Colors - Dark Edition
/// These are constants that can be used in const expressions
class AppColors {
  // Brand Colors
  static const Color primaryIndigo = Color(0xFF4F46E5);
  static const Color primaryIndigoDark = Color(0xFF3730A3);
  static const Color backgroundMain = Color(0xFF0F172A);
  static const Color surfaceCard = Color(0xFF1E293B);
  static const Color surfaceCardSecondary = Color(0xFF334155);
  static const Color textPrimary = Color(0xFFF8FAFC);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color successGreen = Color(0xFF10B981);
  static const Color dangerRed = Color(0xFFEF4444);
  static const Color borderColor = Color(0xFF334155);

  // Gradients (Not const, use in non-const contexts)
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryIndigo, primaryIndigoDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Border Radius
  static const double radiusSmall = 12.0;
  static const double radiusMedium = 20.0;
  static const double radiusLarge = 35.0;
}
