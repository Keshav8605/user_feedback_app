import 'package:flutter/material.dart';

import '../constants/app_strings.dart';
import '../theme/app_radius.dart';
import '../theme/app_spacing.dart';
import '../utils/motion_utils.dart';

/// Animated progress bar showing the current step in the 3-step feedback flow.
class StepProgressIndicator extends StatelessWidget {
  /// Creates a [StepProgressIndicator].
  const StepProgressIndicator({
    required this.currentStep,
    super.key,
    this.totalSteps = 3,
  }) : assert(currentStep >= 1 && currentStep <= totalSteps);

  /// 1-based index of the active step.
  final int currentStep;

  /// Total number of steps in the flow.
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final progress = currentStep / totalSteps;

    return Semantics(
      label: AppStrings.stepOf(currentStep, totalSteps),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppStrings.stepOf(currentStep, totalSteps),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.primary,
                ),
              ),
              Text(
                '${(progress * 100).round()}%',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: AppRadius.fullBorder,
            child: Container(
              height: 6,
              width: double.infinity,
              color: colorScheme.surfaceContainerHighest,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: MotionUtils.duration(
                  context,
                  const Duration(milliseconds: 350),
                ),
                curve: Curves.easeOutCubic,
                builder: (context, value, _) {
                  return FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: value,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: AppRadius.fullBorder,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
