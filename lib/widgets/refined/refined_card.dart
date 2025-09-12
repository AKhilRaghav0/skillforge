import 'package:flutter/material.dart';
import '../../theme/refined_theme.dart';

class RefinedCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? backgroundColor;
  final List<BoxShadow>? shadows;
  final BorderRadius? borderRadius;
  final Border? border;
  final Gradient? gradient;
  final VoidCallback? onTap;
  final bool elevated;

  const RefinedCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.shadows,
    this.borderRadius,
    this.border,
    this.gradient,
    this.onTap,
    this.elevated = false,
  });

  @override
  Widget build(BuildContext context) {
    final cardShadows = shadows ?? (elevated ? RefinedTheme.elevatedShadow : RefinedTheme.cardShadow);
    final cardBorderRadius = borderRadius ?? BorderRadius.circular(12);
    final cardBorder = border ?? const Border.fromBorderSide(
      BorderSide(color: RefinedTheme.borderColor, width: 1),
    );

    Widget card = Container(
      margin: margin ?? const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: backgroundColor ?? RefinedTheme.surfaceDark,
        borderRadius: cardBorderRadius,
        border: cardBorder,
        boxShadow: cardShadows,
        gradient: gradient,
      ),
      child: ClipRRect(
        borderRadius: cardBorderRadius,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: cardBorderRadius,
            child: Padding(
              padding: padding ?? const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ),
      ),
    );

    return card;
  }
}

// Predefined card variants
class RefinedCardVariants {
  static RefinedCard elevated({
    required Widget child,
    EdgeInsets? padding,
    EdgeInsets? margin,
    VoidCallback? onTap,
  }) {
    return RefinedCard(
      child: child,
      elevated: true,
      padding: padding,
      margin: margin,
      onTap: onTap,
    );
  }

  static RefinedCard gradient({
    required Widget child,
    Gradient? gradient,
    EdgeInsets? padding,
    EdgeInsets? margin,
    VoidCallback? onTap,
  }) {
    return RefinedCard(
      child: child,
      gradient: gradient ?? RefinedTheme.cardGradient,
      padding: padding,
      margin: margin,
      onTap: onTap,
    );
  }

  static RefinedCard accent({
    required Widget child,
    Color? accentColor,
    EdgeInsets? padding,
    EdgeInsets? margin,
    VoidCallback? onTap,
  }) {
    return RefinedCard(
      child: child,
      border: Border.all(
        color: accentColor ?? RefinedTheme.accentBlue,
        width: 1,
      ),
      shadows: [
        BoxShadow(
          color: (accentColor ?? RefinedTheme.accentBlue).withOpacity(0.1),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
      padding: padding,
      margin: margin,
      onTap: onTap,
    );
  }
}
