import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

/// Single source of truth for the gradient/shadow "hero header" look used
/// across every screen (was copy-pasted with drifting colors/radii per screen).
class AppGradients {
  AppGradients._();

  static const List<Color> headerColors = [
    Color(0xFF001F4D),
    AppColors.primary,
    AppColors.accent,
    Color(0xFF0099FF),
  ];
  static const List<double> headerStops = [0.0, 0.3, 0.7, 1.0];

  static BoxDecoration header({double radius = 28, double shadowBlur = 20}) {
    return BoxDecoration(
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: headerColors,
        stops: headerStops,
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
      boxShadow: [
        BoxShadow(
          color: const Color(0x33003B7A),
          blurRadius: shadowBlur,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }

  static const LinearGradient primaryButton = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primary, AppColors.accent],
  );

  static List<BoxShadow> buttonShadow([Color? color]) => [
        BoxShadow(
          color: (color ?? AppColors.primary).withValues(alpha: 0.35),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> cardShadow([Color? tint]) => [
        BoxShadow(
          color: (tint ?? Colors.black).withValues(alpha: tint == null ? 0.04 : 0.12),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];
}
