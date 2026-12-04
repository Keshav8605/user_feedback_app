import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';

/// Modal loading overlay that blocks interaction while [isLoading] is true.
class LoadingOverlay extends StatelessWidget {
  /// Creates a [LoadingOverlay].
  const LoadingOverlay({
    required this.isLoading,
    required this.child,
    super.key,
    this.message = AppStrings.loading,
  });

  /// Whether to display the loading overlay.
  final bool isLoading;

  /// Underlying page content.
  final Widget child;

  /// Optional status text shown below the spinner.
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      children: [
        child,
        if (isLoading)
          Positioned.fill(
            child: ColoredBox(
              color: Colors.black.withValues(alpha: 0.35),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.lg,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: AppRadius.lgBorder,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(message, style: theme.textTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
