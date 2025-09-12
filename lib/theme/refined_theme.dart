import 'package:flutter/material.dart';

class RefinedTheme {
  // Refined Color Palette - matching your iOS app quality
  static const Color primaryDark = Color(0xFF0D1117);
  static const Color secondaryDark = Color(0xFF161B22);
  static const Color surfaceDark = Color(0xFF21262D);
  static const Color surfaceVariant = Color(0xFF30363D);
  static const Color borderColor = Color(0xFF30363D);
  
  // Light Theme Colors
  static const Color primaryLight = Color(0xFFFFFFFF);
  static const Color secondaryLight = Color(0xFFF8F9FA);
  static const Color surfaceLight = Color(0xFFF1F3F4);
  static const Color surfaceVariantLight = Color(0xFFE8EAED);
  static const Color borderColorLight = Color(0xFFDADCE0);
  
  // Accent Colors - more refined and subtle
  static const Color accentBlue = Color(0xFF58A6FF);
  static const Color accentPurple = Color(0xFFA78BFA);
  static const Color accentGreen = Color(0xFF56D364);
  static const Color accentOrange = Color(0xFFFFA657);
  static const Color accentRed = Color(0xFFFF7B72);
  static const Color accentYellow = Color(0xFFE3B341);
  
  // Text Colors - better contrast
  static const Color textPrimary = Color(0xFFF0F6FC);
  static const Color textSecondary = Color(0xFF8B949E);
  static const Color textMuted = Color(0xFF6E7681);
  
  // Light Theme Text Colors
  static const Color textPrimaryLight = Color(0xFF1F2937);
  static const Color textSecondaryLight = Color(0xFF6B7280);
  static const Color textMutedLight = Color(0xFF9CA3AF);
  
  // Status Colors
  static const Color success = accentGreen;
  static const Color warning = accentOrange;
  static const Color error = accentRed;
  static const Color info = accentBlue;

  // Refined Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [accentBlue, accentPurple],
    stops: [0.0, 1.0],
  );

  static const LinearGradient surfaceGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surfaceDark, surfaceVariant],
    stops: [0.0, 1.0],
  );

  static const LinearGradient cardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [surfaceDark, Color(0xFF1C2128)],
    stops: [0.0, 1.0],
  );

  // Refined Typography - matching iOS quality
  static const TextStyle largeTitle = TextStyle(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: -0.5,
    height: 1.1,
    fontFamily: 'SF Pro Display',
  );

  static const TextStyle title1 = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: -0.3,
    height: 1.2,
    fontFamily: 'SF Pro Display',
  );

  static const TextStyle title2 = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: -0.2,
    height: 1.3,
    fontFamily: 'SF Pro Display',
  );

  static const TextStyle title3 = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w500,
    color: textPrimary,
    letterSpacing: -0.1,
    height: 1.3,
    fontFamily: 'SF Pro Display',
  );

  static const TextStyle headline = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: -0.1,
    height: 1.3,
    fontFamily: 'SF Pro Text',
  );

  static const TextStyle body = TextStyle(
    fontSize: 17,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    letterSpacing: -0.1,
    height: 1.4,
    fontFamily: 'SF Pro Text',
  );

  static const TextStyle callout = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: textPrimary,
    letterSpacing: -0.1,
    height: 1.4,
    fontFamily: 'SF Pro Text',
  );

  static const TextStyle subhead = TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w400,
    color: textSecondary,
    letterSpacing: -0.1,
    height: 1.4,
    fontFamily: 'SF Pro Text',
  );

  static const TextStyle footnote = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: textMuted,
    letterSpacing: -0.1,
    height: 1.4,
    fontFamily: 'SF Pro Text',
  );

  static const TextStyle caption1 = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textMuted,
    letterSpacing: 0.0,
    height: 1.3,
    fontFamily: 'SF Pro Text',
  );

  static const TextStyle caption2 = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w400,
    color: textMuted,
    letterSpacing: 0.0,
    height: 1.3,
    fontFamily: 'SF Pro Text',
  );

  // Alias for caption1 for backward compatibility
  static const TextStyle caption = caption1;

  // Refined Shadows
  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  static List<BoxShadow> get elevatedShadow => [
    BoxShadow(
      color: Colors.black.withOpacity(0.15),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
  ];

  static List<BoxShadow> get accentShadow => [
    BoxShadow(
      color: accentBlue.withOpacity(0.2),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
    BoxShadow(
      color: accentBlue.withOpacity(0.1),
      blurRadius: 16,
      offset: const Offset(0, 4),
    ),
  ];

  // Theme Data
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: primaryDark,
      colorScheme: const ColorScheme.dark(
        primary: accentBlue,
        secondary: accentPurple,
        surface: surfaceDark,
        background: primaryDark,
        onPrimary: textPrimary,
        onSecondary: textPrimary,
        onSurface: textPrimary,
        onBackground: textPrimary,
        error: error,
        onError: textPrimary,
      ),
      textTheme: const TextTheme(
        displayLarge: largeTitle,
        displayMedium: title1,
        displaySmall: title2,
        headlineLarge: title3,
        headlineMedium: headline,
        headlineSmall: headline,
        bodyLarge: body,
        bodyMedium: callout,
        bodySmall: subhead,
        labelLarge: footnote,
        labelMedium: caption1,
        labelSmall: caption2,
      ),
      cardTheme: CardThemeData(
        color: surfaceDark,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: borderColor, width: 1),
        ),
        shadowColor: Colors.black.withOpacity(0.1),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentBlue,
          foregroundColor: textPrimary,
          elevation: 0,
          shadowColor: accentBlue.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.1,
          ),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryDark,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: title2,
        iconTheme: IconThemeData(color: textPrimary),
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: accentBlue, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: textMuted),
        labelStyle: const TextStyle(color: textSecondary),
      ),
    );
  }

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: accentBlue,
        secondary: accentPurple,
        surface: primaryLight,
        background: secondaryLight,
        error: error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textPrimaryLight,
        onBackground: textPrimaryLight,
        onError: Colors.white,
      ),
      scaffoldBackgroundColor: primaryLight,
      cardColor: surfaceLight,
      dividerColor: borderColorLight,
      textTheme: const TextTheme(
        displayLarge: largeTitle,
        displayMedium: title1,
        displaySmall: title2,
        headlineLarge: headline,
        headlineMedium: headline,
        headlineSmall: headline,
        titleLarge: title1,
        titleMedium: title2,
        titleSmall: title3,
        bodyLarge: body,
        bodyMedium: callout,
        bodySmall: caption1,
        labelLarge: footnote,
        labelMedium: caption1,
        labelSmall: caption1,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return accentBlue;
          }
          return textMutedLight;
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return accentBlue.withOpacity(0.3);
          }
          return surfaceVariantLight;
        }),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: primaryLight,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: title2,
        iconTheme: IconThemeData(color: textPrimaryLight),
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surfaceVariantLight,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderColorLight),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: borderColorLight),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: accentBlue, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        hintStyle: const TextStyle(color: textMutedLight),
        labelStyle: const TextStyle(color: textSecondaryLight),
      ),
    );
  }
}
