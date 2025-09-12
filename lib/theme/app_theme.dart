import 'package:flutter/material.dart';

class AppTheme {
  // Color Palette matching your iOS app design
  static const Color primaryDark = Color(0xFF1A1E2C);
  static const Color secondaryDark = Color(0xFF1A202C);
  static const Color cardDark = Color(0xFF2D3748);
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color accentPurple = Color(0xFF8B5CF6);
  static const Color accentGreen = Color(0xFF10B981);
  static const Color accentOrange = Color(0xFFF59E0B);
  static const Color accentRed = Color(0xFFEF4444);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0AEC0);
  static const Color textMuted = Color(0xFF718096);

  // Glowing effects
  static List<BoxShadow> get glowingBlue => [
    BoxShadow(
      color: accentBlue.withOpacity(0.3),
      blurRadius: 8,
      spreadRadius: 2,
    ),
    BoxShadow(
      color: accentBlue.withOpacity(0.1),
      blurRadius: 16,
      spreadRadius: 4,
    ),
  ];

  static List<BoxShadow> get glowingPurple => [
    BoxShadow(
      color: accentPurple.withOpacity(0.3),
      blurRadius: 8,
      spreadRadius: 2,
    ),
    BoxShadow(
      color: accentPurple.withOpacity(0.1),
      blurRadius: 16,
      spreadRadius: 4,
    ),
  ];

  static List<BoxShadow> get glowingGreen => [
    BoxShadow(
      color: accentGreen.withOpacity(0.3),
      blurRadius: 8,
      spreadRadius: 2,
    ),
    BoxShadow(
      color: accentGreen.withOpacity(0.1),
      blurRadius: 16,
      spreadRadius: 4,
    ),
  ];

  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentBlue, accentPurple],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [cardDark, Color(0xFF2A2F3E)],
  );

  // Typography
  static const TextStyle heading1 = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: textPrimary,
    letterSpacing: -0.5,
  );

  static const TextStyle heading2 = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: textPrimary,
    letterSpacing: -0.3,
  );

  static const TextStyle heading3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: -0.2,
  );

  static const TextStyle bodyLarge = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: textPrimary,
    height: 1.5,
  );

  static const TextStyle bodyMedium = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: textSecondary,
    height: 1.4,
  );

  static const TextStyle bodySmall = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: textMuted,
    height: 1.3,
  );

  static const TextStyle labelLarge = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: 0.1,
  );

  static const TextStyle labelMedium = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    color: textSecondary,
    letterSpacing: 0.2,
  );

  // RPG-themed text styles
  static const TextStyle rpgTitle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w900,
    color: textPrimary,
    letterSpacing: 1.0,
    shadows: [
      Shadow(
        color: accentBlue,
        blurRadius: 4,
        offset: Offset(0, 2),
      ),
    ],
  );

  static const TextStyle rpgSubtitle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: accentBlue,
    letterSpacing: 0.5,
  );

  static const TextStyle rpgLabel = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w700,
    color: accentGreen,
    letterSpacing: 0.8,
  );

  // Theme data
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: primaryDark,
      colorScheme: const ColorScheme.dark(
        primary: accentBlue,
        secondary: accentPurple,
        surface: cardDark,
        background: primaryDark,
        onPrimary: textPrimary,
        onSecondary: textPrimary,
        onSurface: textPrimary,
        onBackground: textPrimary,
      ),
      textTheme: const TextTheme(
        headlineLarge: heading1,
        headlineMedium: heading2,
        headlineSmall: heading3,
        bodyLarge: bodyLarge,
        bodyMedium: bodyMedium,
        bodySmall: bodySmall,
        labelLarge: labelLarge,
        labelMedium: labelMedium,
      ),
      cardTheme: CardThemeData(
        color: cardDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        shadowColor: accentBlue.withOpacity(0.1),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentBlue,
          foregroundColor: textPrimary,
          elevation: 0,
          shadowColor: accentBlue.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: heading2,
        iconTheme: IconThemeData(color: textPrimary),
      ),
    );
  }
}
