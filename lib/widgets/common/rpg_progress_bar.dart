import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class RPGProgressBar extends StatelessWidget {
  final double value;
  final double? maxValue;
  final RPGProgressStyle style;
  final RPGProgressSize size;
  final String? label;
  final Color? backgroundColor;
  final Color? progressColor;
  final bool glowing;
  final bool showPercentage;
  final bool animated;

  const RPGProgressBar({
    super.key,
    required this.value,
    this.maxValue,
    this.style = RPGProgressStyle.primary,
    this.size = RPGProgressSize.medium,
    this.label,
    this.backgroundColor,
    this.progressColor,
    this.glowing = false,
    this.showPercentage = false,
    this.animated = true,
  });

  @override
  Widget build(BuildContext context) {
    final progress = maxValue != null ? (value / maxValue!).clamp(0.0, 1.0) : value.clamp(0.0, 1.0);
    final colors = _getColors();
    final height = _getHeight();
    final borderRadius = _getBorderRadius();

    Widget progressBar = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label!,
                style: _getLabelStyle(),
              ),
              if (showPercentage)
                Text(
                  '${(progress * 100).round()}%',
                  style: _getLabelStyle(),
                ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        Container(
          height: height,
          decoration: BoxDecoration(
            color: backgroundColor ?? colors.backgroundColor,
            borderRadius: BorderRadius.circular(borderRadius),
            boxShadow: glowing ? _getGlowShadows() : null,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(borderRadius),
            child: Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: height,
                  color: backgroundColor ?? colors.backgroundColor,
                ),
                AnimatedContainer(
                  duration: animated ? const Duration(milliseconds: 500) : Duration.zero,
                  curve: Curves.easeInOut,
                  width: MediaQuery.of(context).size.width * progress,
                  height: height,
                  decoration: BoxDecoration(
                    gradient: colors.gradient,
                    borderRadius: BorderRadius.circular(borderRadius),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    return progressBar;
  }

  _ProgressColors _getColors() {
    switch (style) {
      case RPGProgressStyle.primary:
        return _ProgressColors(
          backgroundColor: AppColors.surface,
          gradient: const LinearGradient(
            colors: [AppColors.blue, AppColors.purple],
          ),
        );
      case RPGProgressStyle.success:
        return _ProgressColors(
          backgroundColor: AppColors.surface,
          gradient: const LinearGradient(
            colors: [AppColors.green, Color(0xFF34D399)],
          ),
        );
      case RPGProgressStyle.warning:
        return _ProgressColors(
          backgroundColor: AppColors.surface,
          gradient: const LinearGradient(
            colors: [AppColors.orange, AppColors.yellow],
          ),
        );
      case RPGProgressStyle.danger:
        return _ProgressColors(
          backgroundColor: AppColors.surface,
          gradient: const LinearGradient(
            colors: [AppColors.red, Color(0xFFF87171)],
          ),
        );
      case RPGProgressStyle.magic:
        return _ProgressColors(
          backgroundColor: AppColors.surface,
          gradient: const LinearGradient(
            colors: [AppColors.purple, AppColors.blue],
          ),
        );
      case RPGProgressStyle.fire:
        return _ProgressColors(
          backgroundColor: AppColors.surface,
          gradient: const LinearGradient(
            colors: [AppColors.orange, AppColors.red],
          ),
        );
      case RPGProgressStyle.ice:
        return _ProgressColors(
          backgroundColor: AppColors.surface,
          gradient: const LinearGradient(
            colors: [AppColors.ice, AppColors.blue],
          ),
        );
    }
  }

  TextStyle _getLabelStyle() {
    switch (size) {
      case RPGProgressSize.small:
        return const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: AppColors.textSecondary,
        );
      case RPGProgressSize.medium:
        return const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        );
      case RPGProgressSize.large:
        return const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        );
    }
  }

  double _getHeight() {
    switch (size) {
      case RPGProgressSize.small:
        return 4;
      case RPGProgressSize.medium:
        return 8;
      case RPGProgressSize.large:
        return 12;
    }
  }

  double _getBorderRadius() {
    switch (size) {
      case RPGProgressSize.small:
        return 2;
      case RPGProgressSize.medium:
        return 4;
      case RPGProgressSize.large:
        return 6;
    }
  }

  List<BoxShadow> _getGlowShadows() {
    final colors = _getColors();
    return [
      BoxShadow(
        color: colors.gradient.colors.first.withOpacity(0.3),
        blurRadius: 8,
        spreadRadius: 2,
      ),
      BoxShadow(
        color: colors.gradient.colors.first.withOpacity(0.1),
        blurRadius: 16,
        spreadRadius: 4,
      ),
    ];
  }
}

class _ProgressColors {
  final Color backgroundColor;
  final Gradient gradient;

  _ProgressColors({
    required this.backgroundColor,
    required this.gradient,
  });
}

enum RPGProgressStyle {
  primary,
  success,
  warning,
  danger,
  magic,
  fire,
  ice,
}

enum RPGProgressSize {
  small,
  medium,
  large,
}

// Predefined progress bar variants
class RPGProgressBarVariants {
  static RPGProgressBar xp({
    required double current,
    required double max,
    String? label,
    bool glowing = true,
  }) {
    return RPGProgressBar(
      value: current,
      maxValue: max,
      style: RPGProgressStyle.primary,
      size: RPGProgressSize.medium,
      label: label ?? 'Experience',
      glowing: glowing,
      showPercentage: true,
    );
  }

  static RPGProgressBar health({
    required double current,
    required double max,
    String? label,
    bool glowing = true,
  }) {
    return RPGProgressBar(
      value: current,
      maxValue: max,
      style: RPGProgressStyle.danger,
      size: RPGProgressSize.medium,
      label: label ?? 'Health',
      glowing: glowing,
      showPercentage: true,
    );
  }

  static RPGProgressBar mana({
    required double current,
    required double max,
    String? label,
    bool glowing = true,
  }) {
    return RPGProgressBar(
      value: current,
      maxValue: max,
      style: RPGProgressStyle.magic,
      size: RPGProgressSize.medium,
      label: label ?? 'Mana',
      glowing: glowing,
      showPercentage: true,
    );
  }

  static RPGProgressBar skill({
    required double value,
    String? label,
    RPGProgressStyle style = RPGProgressStyle.primary,
    bool glowing = false,
  }) {
    return RPGProgressBar(
      value: value,
      style: style,
      size: RPGProgressSize.small,
      label: label,
      glowing: glowing,
      showPercentage: true,
    );
  }
}
