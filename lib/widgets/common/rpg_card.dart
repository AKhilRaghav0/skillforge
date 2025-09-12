import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class RPGCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets? padding;
  final EdgeInsets? margin;
  final Color? backgroundColor;
  final List<BoxShadow>? shadows;
  final BorderRadius? borderRadius;
  final Border? border;
  final Gradient? gradient;
  final bool glowing;
  final Color? glowColor;
  final VoidCallback? onTap;

  const RPGCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.backgroundColor,
    this.shadows,
    this.borderRadius,
    this.border,
    this.gradient,
    this.glowing = false,
    this.glowColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardShadows = shadows ?? (glowing ? _getGlowShadows() : _getDefaultShadows());

    Widget card = Container(
      margin: margin ?? const EdgeInsets.all(8),
      decoration: BoxDecoration(
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        boxShadow: cardShadows,
        border: border,
      ),
      child: ClipRRect(
        borderRadius: borderRadius ?? BorderRadius.circular(16),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius ?? BorderRadius.circular(16),
            child: Padding(
              padding: padding ?? const EdgeInsets.all(16),
              child: child,
            ),
          ),
        ),
      ),
    );

    if (gradient != null) {
      card = Container(
        margin: margin ?? const EdgeInsets.all(8),
        decoration: BoxDecoration(
          borderRadius: borderRadius ?? BorderRadius.circular(16),
          boxShadow: cardShadows,
          border: border,
          gradient: gradient,
        ),
        child: ClipRRect(
          borderRadius: borderRadius ?? BorderRadius.circular(16),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: onTap,
              borderRadius: borderRadius ?? BorderRadius.circular(16),
              child: Padding(
                padding: padding ?? const EdgeInsets.all(16),
                child: child,
              ),
            ),
          ),
        ),
      );
    }

    return card;
  }

  List<BoxShadow> _getDefaultShadows() {
    return [
      BoxShadow(
        color: AppColors.primary.withOpacity(0.1),
        blurRadius: 8,
        offset: const Offset(0, 4),
      ),
    ];
  }

  List<BoxShadow> _getGlowShadows() {
    final glow = glowColor ?? AppColors.blue;
    return [
      BoxShadow(
        color: glow.withOpacity(0.3),
        blurRadius: 8,
        spreadRadius: 2,
      ),
      BoxShadow(
        color: glow.withOpacity(0.1),
        blurRadius: 16,
        spreadRadius: 4,
      ),
    ];
  }
}

// Predefined card variants
class RPGCardVariants {
  static RPGCard glowing({
    required Widget child,
    Color? glowColor,
    EdgeInsets? padding,
    EdgeInsets? margin,
    VoidCallback? onTap,
  }) {
    return RPGCard(
      child: child,
      glowing: true,
      glowColor: glowColor,
      padding: padding,
      margin: margin,
      onTap: onTap,
    );
  }

  static RPGCard gradient({
    required Widget child,
    Gradient? gradient,
    EdgeInsets? padding,
    EdgeInsets? margin,
    VoidCallback? onTap,
  }) {
    return RPGCard(
      child: child,
      gradient: gradient ?? const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.blue, AppColors.purple],
      ),
      padding: padding,
      margin: margin,
      onTap: onTap,
    );
  }

  static RPGCard bordered({
    required Widget child,
    Color? borderColor,
    EdgeInsets? padding,
    EdgeInsets? margin,
    VoidCallback? onTap,
  }) {
    return RPGCard(
      child: child,
      border: Border.all(
        color: borderColor ?? AppColors.blue.withOpacity(0.3),
        width: 1,
      ),
      padding: padding,
      margin: margin,
      onTap: onTap,
    );
  }
}
