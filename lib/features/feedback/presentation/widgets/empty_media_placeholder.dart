import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';

/// Friendly empty-state drop zone shown when no media attachments are added.
class EmptyMediaPlaceholder extends StatelessWidget {
  /// Creates an [EmptyMediaPlaceholder].
  const EmptyMediaPlaceholder({required this.onAdd, super.key});

  /// Invoked when the user taps the placeholder to attach media.
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onAdd,
      borderRadius: AppRadius.lgBorder,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: AppRadius.lgBorder,
          border: Border.all(color: colorScheme.outline),
          color: colorScheme.surface.withValues(alpha: 0.6),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.cloud_upload_outlined,
                size: 40,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              AppStrings.noMediaTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}
