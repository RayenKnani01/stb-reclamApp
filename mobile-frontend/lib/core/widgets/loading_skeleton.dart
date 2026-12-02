import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

/// A single shimmering placeholder block, replacing the ad hoc
/// Shimmer.fromColors(...) blocks duplicated across home/claims-list.
class SkeletonBox extends StatelessWidget {
  const SkeletonBox({
    super.key,
    this.height = 80,
    this.width,
    this.borderRadius = 16,
    this.margin,
  });

  final double height;
  final double? width;
  final double borderRadius;
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        height: height,
        width: width,
        margin: margin,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadius),
        ),
      ),
    );
  }
}

/// Subtle fade + rise-in entrance animation for list/card items. Self-contained
/// (no AnimationController to manage) and purely presentational — safe to wrap
/// around any widget without touching its data or behavior.
class FadeInUp extends StatelessWidget {
  const FadeInUp({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 380),
  });

  final Widget child;
  final Duration delay;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final totalMs = duration.inMilliseconds + delay.inMilliseconds;
    return TweenAnimationBuilder<double>(
      // No explicit key: `child` is usually a fresh, non-const instance on every
      // rebuild (e.g. a TextFormField), and Widget.hashCode defaults to identity —
      // keying on it forced Flutter to tear down and recreate this whole subtree
      // (including the child's focus/editing state) on every single rebuild of
      // whatever ancestor rebuilds this FadeInUp (a BlocBuilder, setState, etc.),
      // which made wrapped text fields randomly lose focus while typing.
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: totalMs),
      curve: Curves.easeOutCubic,
      builder: (context, raw, animatedChild) {
        final t = totalMs == 0
            ? 1.0
            : (((raw * totalMs) - delay.inMilliseconds) / duration.inMilliseconds).clamp(0.0, 1.0);
        return Opacity(
          opacity: t,
          child: Transform.translate(offset: Offset(0, (1 - t) * 14), child: animatedChild),
        );
      },
      child: child,
    );
  }
}

/// A vertical list of skeleton blocks (loading state for list screens).
class SkeletonList extends StatelessWidget {
  const SkeletonList({
    super.key,
    this.count = 5,
    this.itemHeight = 100,
    this.padding = const EdgeInsets.all(20),
    this.spacing = 12,
  });

  final int count;
  final double itemHeight;
  final EdgeInsetsGeometry padding;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: padding,
      itemCount: count,
      separatorBuilder: (_, __) => SizedBox(height: spacing),
      itemBuilder: (_, __) => SkeletonBox(height: itemHeight),
    );
  }
}
