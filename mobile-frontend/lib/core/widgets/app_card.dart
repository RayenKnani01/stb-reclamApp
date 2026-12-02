import 'package:flutter/material.dart';

/// The rounded white card + soft shadow recipe repeated across every screen
/// (stat cards, claim cards, detail sections). Centralized so shadow/radius
/// tuning happens once.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 20,
    this.accentColor,
    this.onTap,
    this.margin,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  /// When set, draws a colored left accent border (used for claim cards).
  final Color? accentColor;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      margin: margin,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.white.withValues(alpha: 0.95)],
        ),
        borderRadius: BorderRadius.circular(borderRadius),
        border: accentColor != null
            ? Border(left: BorderSide(color: accentColor!, width: 4))
            : null,
        boxShadow: [
          BoxShadow(
            color: (accentColor ?? const Color(0xFF0F172A)).withValues(alpha: accentColor != null ? 0.12 : 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
            spreadRadius: -4,
          ),
          BoxShadow(
            color: (accentColor ?? Colors.black).withValues(alpha: accentColor != null ? 0.06 : 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: onTap == null
          ? Padding(padding: padding, child: child)
          : Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(borderRadius),
                child: Padding(padding: padding, child: child),
              ),
            ),
    );
    return card;
  }
}
