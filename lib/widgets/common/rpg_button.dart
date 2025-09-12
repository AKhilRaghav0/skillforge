import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_text_styles.dart';

class RPGButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final RPGButtonStyle style;
  final RPGButtonSize size;
  final Widget? icon;
  final bool isLoading;
  final bool glowing;
  final Color? glowColor;

  const RPGButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = RPGButtonStyle.primary,
    this.size = RPGButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.glowing = false,
    this.glowColor,
  });

  @override
  Widget build(BuildContext context) {
    final buttonStyle = _getButtonStyle();
    final textStyle = _getTextStyle();
    final padding = _getPadding();

    Widget button = ElevatedButton(
      onPressed: isLoading ? null : onPressed,
      style: buttonStyle,
      child: isLoading
          ? SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  style == RPGButtonStyle.primary ? AppColors.textPrimary : AppColors.blue,
                ),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  icon!,
                  const SizedBox(width: 8),
                ],
                Text(text, style: textStyle),
              ],
            ),
    );

    if (glowing) {
      button = Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(_getBorderRadius()),
          boxShadow: _getGlowShadows(),
        ),
        child: button,
      );
    }

    return button;
  }

  ButtonStyle _getButtonStyle() {
    final colors = _getColors();
    final borderRadius = _getBorderRadius();

    return ElevatedButton.styleFrom(
      backgroundColor: colors.backgroundColor,
      foregroundColor: colors.foregroundColor,
      elevation: 0,
      shadowColor: colors.shadowColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(borderRadius),
        side: colors.borderColor != null
            ? BorderSide(color: colors.borderColor!, width: 1)
            : BorderSide.none,
      ),
      padding: _getPadding(),
    );
  }

  TextStyle _getTextStyle() {
    switch (size) {
      case RPGButtonSize.small:
        return AppTextStyles.buttonSmall;
      case RPGButtonSize.medium:
        return AppTextStyles.buttonMedium;
      case RPGButtonSize.large:
        return AppTextStyles.buttonLarge;
    }
  }

  double _getBorderRadius() {
    switch (size) {
      case RPGButtonSize.small:
        return 8;
      case RPGButtonSize.medium:
        return 12;
      case RPGButtonSize.large:
        return 16;
    }
  }

  _ButtonColors _getColors() {
    switch (style) {
      case RPGButtonStyle.primary:
        return _ButtonColors(
          backgroundColor: AppColors.blue,
          foregroundColor: AppColors.textPrimary,
          shadowColor: AppColors.blue.withOpacity(0.3),
        );
      case RPGButtonStyle.secondary:
        return _ButtonColors(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.blue,
          borderColor: AppColors.blue,
          shadowColor: AppColors.blue.withOpacity(0.1),
        );
      case RPGButtonStyle.success:
        return _ButtonColors(
          backgroundColor: AppColors.green,
          foregroundColor: AppColors.textPrimary,
          shadowColor: AppColors.green.withOpacity(0.3),
        );
      case RPGButtonStyle.warning:
        return _ButtonColors(
          backgroundColor: AppColors.orange,
          foregroundColor: AppColors.textPrimary,
          shadowColor: AppColors.orange.withOpacity(0.3),
        );
      case RPGButtonStyle.danger:
        return _ButtonColors(
          backgroundColor: AppColors.red,
          foregroundColor: AppColors.textPrimary,
          shadowColor: AppColors.red.withOpacity(0.3),
        );
      case RPGButtonStyle.ghost:
        return _ButtonColors(
          backgroundColor: Colors.transparent,
          foregroundColor: AppColors.textSecondary,
          shadowColor: Colors.transparent,
        );
    }
  }

  List<BoxShadow> _getGlowShadows() {
    final glow = glowColor ?? _getColors().backgroundColor;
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

class _ButtonColors {
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final Color shadowColor;

  _ButtonColors({
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
    required this.shadowColor,
  });
}

enum RPGButtonStyle {
  primary,
  secondary,
  success,
  warning,
  danger,
  ghost,
}

enum RPGButtonSize {
  small,
  medium,
  large,
}

// Predefined button variants
class RPGButtonVariants {
  static RPGButton glowing({
    required String text,
    VoidCallback? onPressed,
    RPGButtonStyle style = RPGButtonStyle.primary,
    RPGButtonSize size = RPGButtonSize.medium,
    Widget? icon,
    bool isLoading = false,
    Color? glowColor,
  }) {
    return RPGButton(
      text: text,
      onPressed: onPressed,
      style: style,
      size: size,
      icon: icon,
      isLoading: isLoading,
      glowing: true,
      glowColor: glowColor,
    );
  }

  static RPGButton withIcon({
    required String text,
    required IconData icon,
    VoidCallback? onPressed,
    RPGButtonStyle style = RPGButtonStyle.primary,
    RPGButtonSize size = RPGButtonSize.medium,
    bool isLoading = false,
    bool glowing = false,
  }) {
    return RPGButton(
      text: text,
      onPressed: onPressed,
      style: style,
      size: size,
      icon: Icon(icon, size: _getIconSize(size)),
      isLoading: isLoading,
      glowing: glowing,
    );
  }

  static double _getIconSize(RPGButtonSize size) {
    switch (size) {
      case RPGButtonSize.small:
        return 16;
      case RPGButtonSize.medium:
        return 20;
      case RPGButtonSize.large:
        return 24;
    }
  }
}
