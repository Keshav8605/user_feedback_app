import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../theme/app_radius.dart';
import '../utils/motion_utils.dart';

/// Lightweight shimmer placeholder box for loading states.
class ShimmerBox extends StatelessWidget {
  /// Creates a [ShimmerBox].
  const ShimmerBox({
    super.key,
    this.width = double.infinity,
    this.height = 16,
    this.borderRadius,
  });

  /// Box width.
  final double width;

  /// Box height.
  final double height;

  /// Optional corner radius (defaults to [AppRadius.mdBorder]).
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: borderRadius ?? AppRadius.mdBorder,
      ),
    );

    if (MotionUtils.isReduced(context)) return box;
    return box
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(
          duration: 900.ms,
          color: colorScheme.surface.withValues(alpha: 0.45),
        );
  }
}
