import 'package:flutter/material.dart';

class AppColors {
  // Primary Colors
  static const Color primary = Color(0xFF1A1E2C);
  static const Color secondary = Color(0xFF1A202C);
  static const Color surface = Color(0xFF2D3748);
  static const Color surfaceVariant = Color(0xFF2A2F3E);

  // Accent Colors
  static const Color blue = Color(0xFF3B82F6);
  static const Color purple = Color(0xFF8B5CF6);
  static const Color green = Color(0xFF10B981);
  static const Color orange = Color(0xFFF59E0B);
  static const Color red = Color(0xFFEF4444);
  static const Color yellow = Color(0xFFFCD34D);

  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFA0AEC0);
  static const Color textMuted = Color(0xFF718096);

  // Status Colors
  static const Color success = green;
  static const Color warning = orange;
  static const Color error = red;
  static const Color info = blue;

  // RPG Theme Colors
  static const Color gold = Color(0xFFFFD700);
  static const Color silver = Color(0xFFC0C0C0);
  static const Color bronze = Color(0xFFCD7F32);
  static const Color magic = purple;
  static const Color fire = red;
  static const Color ice = Color(0xFF87CEEB);
  static const Color poison = green;

  // Gradient Colors
  static const List<Color> blueGradient = [blue, purple];
  static const List<Color> fireGradient = [orange, red];
  static const List<Color> magicGradient = [purple, blue];
  static const List<Color> successGradient = [green, Color(0xFF34D399)];

  // Glow Effects
  static Color glowBlue = blue.withOpacity(0.3);
  static Color glowPurple = purple.withOpacity(0.3);
  static Color glowGreen = green.withOpacity(0.3);
  static Color glowOrange = orange.withOpacity(0.3);
  static Color glowRed = red.withOpacity(0.3);

  // Helper methods
  static Color withOpacity(Color color, double opacity) {
    return color.withOpacity(opacity);
  }

  static Color darken(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslDark = hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }

  static Color lighten(Color color, [double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(color);
    final hslLight = hsl.withLightness((hsl.lightness + amount).clamp(0.0, 1.0));
    return hslLight.toColor();
  }
}
