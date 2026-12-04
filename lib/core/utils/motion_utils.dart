import 'package:flutter/widgets.dart';

/// Helpers for respecting the user's reduced-motion accessibility setting.
abstract final class MotionUtils {
  /// Returns `true` when the OS requests reduced or disabled animations.
  static bool isReduced(BuildContext context) {
    return MediaQuery.maybeDisableAnimationsOf(context) ?? false;
  }

  /// Returns [Duration.zero] when reduced motion is enabled, else [normal].
  static Duration duration(BuildContext context, Duration normal) {
    return isReduced(context) ? Duration.zero : normal;
  }
}
