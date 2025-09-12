import 'package:flutter/material.dart';
import '../../theme/refined_theme.dart';

class RefinedButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final RefinedButtonStyle style;
  final RefinedButtonSize size;
  final Widget? icon;
  final bool isLoading;
  final bool fullWidth;

  const RefinedButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = RefinedButtonStyle.primary,
    this.size = RefinedButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final buttonStyle = _getButtonStyle();
    final textStyle = _getTextStyle();
    final padding = _getPadding();
    final borderRadius = _getBorderRadius();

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
                  style == RefinedButtonStyle.primary ? RefinedTheme.textPrimary : RefinedTheme.accentBlue,
                ),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  icon!,
                  const SizedBox(width: 8),
                ],
                Text(text, style: textStyle),
              ],
            ),
    );

    if (fullWidth) {
      button = SizedBox(
        width: double.infinity,
        child: button,
      );
    }

    return button;
  }

  ButtonStyle _getButtonStyle() {
    final colors = _getColors();
    final borderRadius = _getBorderRadius();
    final padding = _getPadding();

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
      padding: padding,
    );
  }

  TextStyle _getTextStyle() {
    switch (size) {
      case RefinedButtonSize.small:
        return RefinedTheme.footnote.copyWith(
          fontWeight: FontWeight.w600,
          color: _getColors().foregroundColor,
        );
      case RefinedButtonSize.medium:
        return RefinedTheme.callout.copyWith(
          fontWeight: FontWeight.w600,
          color: _getColors().foregroundColor,
        );
      case RefinedButtonSize.large:
        return RefinedTheme.body.copyWith(
          fontWeight: FontWeight.w600,
          color: _getColors().foregroundColor,
        );
    }
  }

  EdgeInsets _getPadding() {
    switch (size) {
      case RefinedButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 10);
      case RefinedButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 14);
      case RefinedButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 18);
    }
  }

  double _getBorderRadius() {
    switch (size) {
      case RefinedButtonSize.small:
        return 8;
      case RefinedButtonSize.medium:
        return 10;
      case RefinedButtonSize.large:
        return 12;
    }
  }

  _ButtonColors _getColors() {
    switch (style) {
      case RefinedButtonStyle.primary:
        return _ButtonColors(
          backgroundColor: RefinedTheme.accentBlue,
          foregroundColor: RefinedTheme.textPrimary,
          shadowColor: RefinedTheme.accentBlue.withOpacity(0.3),
        );
      case RefinedButtonStyle.secondary:
        return _ButtonColors(
          backgroundColor: Colors.transparent,
          foregroundColor: RefinedTheme.accentBlue,
          borderColor: RefinedTheme.accentBlue,
          shadowColor: RefinedTheme.accentBlue.withOpacity(0.1),
        );
      case RefinedButtonStyle.success:
        return _ButtonColors(
          backgroundColor: RefinedTheme.success,
          foregroundColor: RefinedTheme.textPrimary,
          shadowColor: RefinedTheme.success.withOpacity(0.3),
        );
      case RefinedButtonStyle.warning:
        return _ButtonColors(
          backgroundColor: RefinedTheme.warning,
          foregroundColor: RefinedTheme.textPrimary,
          shadowColor: RefinedTheme.warning.withOpacity(0.3),
        );
      case RefinedButtonStyle.danger:
        return _ButtonColors(
          backgroundColor: RefinedTheme.error,
          foregroundColor: RefinedTheme.textPrimary,
          shadowColor: RefinedTheme.error.withOpacity(0.3),
        );
      case RefinedButtonStyle.ghost:
        return _ButtonColors(
          backgroundColor: Colors.transparent,
          foregroundColor: RefinedTheme.textSecondary,
          shadowColor: Colors.transparent,
        );
    }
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

enum RefinedButtonStyle {
  primary,
  secondary,
  success,
  warning,
  danger,
  ghost,
}

enum RefinedButtonSize {
  small,
  medium,
  large,
}

// Predefined button variants
class RefinedButtonVariants {
  static RefinedButton withIcon({
    required String text,
    required IconData icon,
    VoidCallback? onPressed,
    RefinedButtonStyle style = RefinedButtonStyle.primary,
    RefinedButtonSize size = RefinedButtonSize.medium,
    bool isLoading = false,
    bool fullWidth = false,
  }) {
    return RefinedButton(
      text: text,
      onPressed: onPressed,
      style: style,
      size: size,
      icon: Icon(icon, size: _getIconSize(size)),
      isLoading: isLoading,
      fullWidth: fullWidth,
    );
  }

  static double _getIconSize(RefinedButtonSize size) {
    switch (size) {
      case RefinedButtonSize.small:
        return 16;
      case RefinedButtonSize.medium:
        return 18;
      case RefinedButtonSize.large:
        return 20;
    }
  }
}
