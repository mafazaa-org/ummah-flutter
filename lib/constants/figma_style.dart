import 'package:flutter/material.dart';

/// Visual styling constants to match the provided Figma (light, rounded, blue + pastel gradient).
///
/// IMPORTANT:
/// - Keep this file **UI-only** (no logic/state).
/// - Use it only in the Figma-mapped surfaces to avoid redesigning other screens.
class FigmaStyle {
  // Brand / theme
  static const Color primary = Color(0xFF4A90E2);
  static const Color gradientTop = Color(0xFFF6D1E7);
  static const Color gradientBottom = Color(0xFFC7D9FF);

  // Surfaces / text
  static const Color surface = Color(0xFFFFFFFF);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color divider = Color(0xFFE5E7EB);
  static const Color bubbleOther = Color(0xFFF3F4F6);

  // Typography (best-effort system fallback)
  static const String fontFamily = 'Inter';
  static const List<String> fontFamilyFallback = <String>[
    'SF Pro Display',
    'SF Pro Text',
    'Inter',
    'Poppins',
  ];

  // Radii (large)
  static const double radiusLarge = 28.0;
  static const double radiusMedium = 20.0;
  static const double radiusSmall = 14.0;

  // Gradients
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: <Color>[gradientTop, gradientBottom],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Shadows (soft, light theme)
  static final List<BoxShadow> cardShadow = <BoxShadow>[
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 22,
      offset: const Offset(0, 10),
      spreadRadius: -6,
    ),
  ];

  static final List<BoxShadow> floatingBarShadow = <BoxShadow>[
    BoxShadow(
      color: Colors.black.withOpacity(0.10),
      blurRadius: 26,
      offset: const Offset(0, 12),
      spreadRadius: -10,
    ),
  ];

  static final List<BoxShadow> floatingButtonShadow = <BoxShadow>[
    BoxShadow(
      color: primary.withOpacity(0.3),
      blurRadius: 20,
      offset: const Offset(0, 8),
      spreadRadius: -4,
    ),
  ];
}


