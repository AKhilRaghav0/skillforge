import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

class RPGBadge extends StatelessWidget {
  final String text;
  final RPGBadgeStyle style;
  final RPGBadgeSize size;
  final Widget? icon;
  final bool glowing;
  final Color? glowColor;

  const RPGBadge({
    super.key,
    required this.text,
    this.style = RPGBadgeStyle.primary,
    this.size = RPGBadgeSize.medium,
    this.icon,
    this.glowing = false,
    this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = _getColors();
    final textStyle = _getTextStyle();
    final padding = _getPadding();
    final borderRadius = _getBorderRadius();

    Widget badge = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.backgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: colors.borderColor != null
            ? Border.all(color: colors.borderColor!, width: 1)
            : null,
        boxShadow: glowing ? _getGlowShadows() : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            icon!,
            const SizedBox(width: 4),
          ],
          Text(text, style: textStyle),
        ],
      ),
    );

    return badge;
  }

  _BadgeColors _getColors() {
    switch (style) {
      case RPGBadgeStyle.primary:
        return _BadgeColors(
          backgroundColor: AppColors.blue,
          textColor: AppColors.textPrimary,
        );
      case RPGBadgeStyle.secondary:
        return _BadgeColors(
          backgroundColor: AppColors.surface,
          textColor: AppColors.textSecondary,
          borderColor: AppColors.textMuted,
        );
      case RPGBadgeStyle.success:
        return _BadgeColors(
          backgroundColor: AppColors.green,
          textColor: AppColors.textPrimary,
        );
      case RPGBadgeStyle.warning:
        return _BadgeColors(
          backgroundColor: AppColors.orange,
          textColor: AppColors.textPrimary,
        );
      case RPGBadgeStyle.danger:
        return _BadgeColors(
          backgroundColor: AppColors.red,
          textColor: AppColors.textPrimary,
        );
      case RPGBadgeStyle.info:
        return _BadgeColors(
          backgroundColor: AppColors.purple,
          textColor: AppColors.textPrimary,
        );
      case RPGBadgeStyle.gold:
        return _BadgeColors(
          backgroundColor: AppColors.gold,
          textColor: AppColors.primary,
        );
      case RPGBadgeStyle.silver:
        return _BadgeColors(
          backgroundColor: AppColors.silver,
          textColor: AppColors.primary,
        );
      case RPGBadgeStyle.bronze:
        return _BadgeColors(
          backgroundColor: AppColors.bronze,
          textColor: AppColors.textPrimary,
        );
    }
  }

  TextStyle _getTextStyle() {
    final colors = _getColors();
    switch (size) {
      case RPGBadgeSize.small:
        return AppTextStyles.badge.copyWith(color: colors.textColor);
      case RPGBadgeSize.medium:
        return AppTextStyles.chip.copyWith(color: colors.textColor);
      case RPGBadgeSize.large:
        return AppTextStyles.labelMedium.copyWith(color: colors.textColor);
    }
  }

  EdgeInsets _getPadding() {
    switch (size) {
      case RPGBadgeSize.small:
        return const EdgeInsets.symmetric(horizontal: 6, vertical: 2);
      case RPGBadgeSize.medium:
        return const EdgeInsets.symmetric(horizontal: 8, vertical: 4);
      case RPGBadgeSize.large:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
    }
  }

  double _getBorderRadius() {
    switch (size) {
      case RPGBadgeSize.small:
        return 4;
      case RPGBadgeSize.medium:
        return 8;
      case RPGBadgeSize.large:
        return 12;
    }
  }

  List<BoxShadow> _getGlowShadows() {
    final glow = glowColor ?? _getColors().backgroundColor;
    return [
      BoxShadow(
        color: glow.withOpacity(0.4),
        blurRadius: 6,
        spreadRadius: 1,
      ),
      BoxShadow(
        color: glow.withOpacity(0.2),
        blurRadius: 12,
        spreadRadius: 2,
      ),
    ];
  }
}

class _BadgeColors {
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;

  _BadgeColors({
    required this.backgroundColor,
    required this.textColor,
    this.borderColor,
  });
}

enum RPGBadgeStyle {
  primary,
  secondary,
  success,
  warning,
  danger,
  info,
  gold,
  silver,
  bronze,
}

enum RPGBadgeSize {
  small,
  medium,
  large,
}

// Predefined badge variants
class RPGBadgeVariants {
  static RPGBadge glowing({
    required String text,
    RPGBadgeStyle style = RPGBadgeStyle.primary,
    RPGBadgeSize size = RPGBadgeSize.medium,
    Widget? icon,
    Color? glowColor,
  }) {
    return RPGBadge(
      text: text,
      style: style,
      size: size,
      icon: icon,
      glowing: true,
      glowColor: glowColor,
    );
  }

  static RPGBadge withIcon({
    required String text,
    required IconData icon,
    RPGBadgeStyle style = RPGBadgeStyle.primary,
    RPGBadgeSize size = RPGBadgeSize.medium,
    bool glowing = false,
  }) {
    return RPGBadge(
      text: text,
      style: style,
      size: size,
      icon: Icon(icon, size: _getIconSize(size)),
      glowing: glowing,
    );
  }

  static double _getIconSize(RPGBadgeSize size) {
    switch (size) {
      case RPGBadgeSize.small:
        return 10;
      case RPGBadgeSize.medium:
        return 12;
      case RPGBadgeSize.large:
        return 14;
    }
  }

  // Common badge types
  static RPGBadge level(int level) {
    return RPGBadge(
      text: 'Lv. $level',
      style: RPGBadgeStyle.gold,
      size: RPGBadgeSize.medium,
      glowing: true,
    );
  }

  static RPGBadge xp(int xp) {
    return RPGBadge(
      text: '$xp XP',
      style: RPGBadgeStyle.primary,
      size: RPGBadgeSize.medium,
    );
  }

  static RPGBadge streak(int streak) {
    return RPGBadge(
      text: '$streak 🔥',
      style: RPGBadgeStyle.warning,
      size: RPGBadgeSize.medium,
      glowing: true,
    );
  }

  static RPGBadge score(int score) {
    return RPGBadge(
      text: '$score%',
      style: score >= 80 ? RPGBadgeStyle.success : 
             score >= 60 ? RPGBadgeStyle.warning : RPGBadgeStyle.danger,
      size: RPGBadgeSize.medium,
    );
  }
}
