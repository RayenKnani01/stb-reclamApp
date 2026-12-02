import 'package:flutter/material.dart';

enum SnackType { success, error, info, warning }

/// Icon + message SnackBar, colored by [SnackType]. Replaces the hand-built
/// blocks duplicated across login/otp/register screens.
class AppSnackbar {
  AppSnackbar._();

  static const _config = {
    SnackType.success: (Icons.check_circle_outline_rounded, Color(0xFF28A745)),
    SnackType.error: (Icons.error_outline_rounded, Color(0xFFDC3545)),
    SnackType.info: (Icons.info_outline_rounded, Color(0xFF0066CC)),
    SnackType.warning: (Icons.warning_amber_rounded, Color(0xFFFF6B35)),
  };

  static void show(
    BuildContext context,
    String message, {
    SnackType type = SnackType.info,
  }) {
    final (icon, color) = _config[type]!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.all(16),
        ),
      );
  }
}
