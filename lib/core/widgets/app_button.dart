import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_spacing.dart';
import '../utils/motion_utils.dart';

/// Visual style variants for [AppButton].
enum AppButtonVariant {
  /// Solid primary button.
  primary,

  /// Bordered outlined button.
  outlined,
}

/// Reusable button with loading state, haptic feedback, and press-scale motion.
class AppButton extends StatefulWidget {
  /// Creates an [AppButton].
  const AppButton({
    required this.label,
    required this.onPressed,
    super.key,
    this.isLoading = false,
    this.icon,
    this.variant = AppButtonVariant.primary,
  });

  /// Button text label.
  final String label;

  /// Callback invoked on tap; disabled when null or [isLoading] is true.
  final VoidCallback? onPressed;

  /// Displays a centered progress indicator and disables interaction.
  final bool isLoading;

  /// Optional leading widget (e.g. an icon or custom logo).
  final Widget? icon;

  /// Button style variant.
  final AppButtonVariant variant;

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> {
  bool _pressed = false;

  void _handleTapDown(TapDownDetails _) {
    if (widget.onPressed != null && !widget.isLoading) {
      setState(() => _pressed = true);
    }
  }

  void _handleTapEnd() {
    if (_pressed) setState(() => _pressed = false);
  }

  void _handlePressed() {
    HapticFeedback.lightImpact();
    widget.onPressed?.call();
  }

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = widget.isLoading || widget.onPressed == null
        ? null
        : _handlePressed;
    final colorScheme = Theme.of(context).colorScheme;
    final reducedMotion = MotionUtils.isReduced(context);

    final child = AnimatedSwitcher(
      duration: MotionUtils.duration(
        context,
        const Duration(milliseconds: 200),
      ),
      child: widget.isLoading
          ? SizedBox(
              key: const ValueKey('loading'),
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                valueColor: AlwaysStoppedAnimation<Color>(
                  widget.variant == AppButtonVariant.primary
                      ? colorScheme.onPrimary
                      : colorScheme.primary,
                ),
              ),
            )
          : Row(
              key: const ValueKey('content'),
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.icon != null) ...[
                  widget.icon!,
                  const SizedBox(width: AppSpacing.sm),
                ],
                Flexible(
                  child: Text(widget.label, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
    );

    final button = switch (widget.variant) {
      AppButtonVariant.primary => ElevatedButton(
        onPressed: effectiveOnPressed,
        child: child,
      ),
      AppButtonVariant.outlined => OutlinedButton(
        onPressed: effectiveOnPressed,
        child: child,
      ),
    };

    return Listener(
      onPointerDown: (_) => _handleTapDown(TapDownDetails()),
      onPointerUp: (_) => _handleTapEnd(),
      onPointerCancel: (_) => _handleTapEnd(),
      child: AnimatedScale(
        scale: (!reducedMotion && _pressed) ? 0.97 : 1.0,
        duration: MotionUtils.duration(
          context,
          const Duration(milliseconds: 120),
        ),
        curve: Curves.easeOut,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: button,
        ),
      ),
    );
  }
}
