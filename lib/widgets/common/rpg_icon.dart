import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class RPGIcon extends StatelessWidget {
  final IconData icon;
  final double? size;
  final Color? color;
  final bool glowing;
  final Color? glowColor;
  final RPGIconStyle style;

  const RPGIcon({
    super.key,
    required this.icon,
    this.size,
    this.color,
    this.glowing = false,
    this.glowColor,
    this.style = RPGIconStyle.primary,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = color ?? _getColor();
    final iconSize = size ?? _getSize();

    Widget iconWidget = Icon(
      icon,
      size: iconSize,
      color: iconColor,
    );

    if (glowing) {
      iconWidget = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(iconSize / 2),
          boxShadow: _getGlowShadows(),
        ),
        child: iconWidget,
      );
    }

    return iconWidget;
  }

  Color _getColor() {
    switch (style) {
      case RPGIconStyle.primary:
        return AppColors.blue;
      case RPGIconStyle.secondary:
        return AppColors.textSecondary;
      case RPGIconStyle.success:
        return AppColors.green;
      case RPGIconStyle.warning:
        return AppColors.orange;
      case RPGIconStyle.danger:
        return AppColors.red;
      case RPGIconStyle.info:
        return AppColors.purple;
      case RPGIconStyle.gold:
        return AppColors.gold;
      case RPGIconStyle.silver:
        return AppColors.silver;
      case RPGIconStyle.bronze:
        return AppColors.bronze;
      case RPGIconStyle.magic:
        return AppColors.purple;
      case RPGIconStyle.fire:
        return AppColors.red;
      case RPGIconStyle.ice:
        return AppColors.ice;
    }
  }

  double _getSize() {
    return 24.0;
  }

  List<BoxShadow> _getGlowShadows() {
    final glow = glowColor ?? _getColor();
    return [
      BoxShadow(
        color: glow.withOpacity(0.4),
        blurRadius: 8,
        spreadRadius: 2,
      ),
      BoxShadow(
        color: glow.withOpacity(0.2),
        blurRadius: 16,
        spreadRadius: 4,
      ),
    ];
  }
}

enum RPGIconStyle {
  primary,
  secondary,
  success,
  warning,
  danger,
  info,
  gold,
  silver,
  bronze,
  magic,
  fire,
  ice,
}

// Predefined icon variants
class RPGIconVariants {
  static RPGIcon glowing({
    required IconData icon,
    double? size,
    Color? color,
    Color? glowColor,
    RPGIconStyle style = RPGIconStyle.primary,
  }) {
    return RPGIcon(
      icon: icon,
      size: size,
      color: color,
      glowing: true,
      glowColor: glowColor,
      style: style,
    );
  }

  // Common RPG icons
  static RPGIcon sword({double? size, bool glowing = false}) {
    return RPGIcon(
      icon: Icons.flash_on,
      size: size,
      style: RPGIconStyle.gold,
      glowing: glowing,
    );
  }

  static RPGIcon shield({double? size, bool glowing = false}) {
    return RPGIcon(
      icon: Icons.shield,
      size: size,
      style: RPGIconStyle.primary,
      glowing: glowing,
    );
  }

  static RPGIcon trophy({double? size, bool glowing = false}) {
    return RPGIcon(
      icon: Icons.emoji_events,
      size: size,
      style: RPGIconStyle.gold,
      glowing: glowing,
    );
  }

  static RPGIcon star({double? size, bool glowing = false}) {
    return RPGIcon(
      icon: Icons.star,
      size: size,
      style: RPGIconStyle.warning,
      glowing: glowing,
    );
  }

  static RPGIcon fire({double? size, bool glowing = false}) {
    return RPGIcon(
      icon: Icons.local_fire_department,
      size: size,
      style: RPGIconStyle.fire,
      glowing: glowing,
    );
  }

  static RPGIcon magic({double? size, bool glowing = false}) {
    return RPGIcon(
      icon: Icons.auto_awesome,
      size: size,
      style: RPGIconStyle.magic,
      glowing: glowing,
    );
  }

  static RPGIcon lightning({double? size, bool glowing = false}) {
    return RPGIcon(
      icon: Icons.bolt,
      size: size,
      style: RPGIconStyle.warning,
      glowing: glowing,
    );
  }

  static RPGIcon heart({double? size, bool glowing = false}) {
    return RPGIcon(
      icon: Icons.favorite,
      size: size,
      style: RPGIconStyle.danger,
      glowing: glowing,
    );
  }

  static RPGIcon gem({double? size, bool glowing = false}) {
    return RPGIcon(
      icon: Icons.diamond,
      size: size,
      style: RPGIconStyle.info,
      glowing: glowing,
    );
  }

  static RPGIcon crown({double? size, bool glowing = false}) {
    return RPGIcon(
      icon: Icons.workspace_premium,
      size: size,
      style: RPGIconStyle.gold,
      glowing: glowing,
    );
  }
}
