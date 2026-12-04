import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';

/// Shows a confirmation dialog before discarding unsaved feedback changes.
Future<bool> showDiscardChangesDialog(BuildContext context) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text(AppStrings.discardTitle),
      content: const Text(AppStrings.discardMessage),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text(AppStrings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text(AppStrings.discard),
        ),
      ],
    ),
  );
  return result ?? false;
}
