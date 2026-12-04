import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';

/// Styled text field with animated floating label and validation support.
class AppTextField extends StatelessWidget {
  /// Creates an [AppTextField].
  const AppTextField({
    required this.label,
    super.key,
    this.controller,
    this.hint,
    this.validator,
    this.onChanged,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.prefixIcon,
    this.enabled = true,
    this.autofillHints,
  });

  /// Floating label text.
  final String label;

  /// Optional text editing controller.
  final TextEditingController? controller;

  /// Optional placeholder hint.
  final String? hint;

  /// Form field validator.
  final String? Function(String?)? validator;

  /// Callback invoked on text changes.
  final ValueChanged<String>? onChanged;

  /// Keyboard type for input.
  final TextInputType? keyboardType;

  /// Action button on the soft keyboard.
  final TextInputAction? textInputAction;

  /// Maximum number of lines.
  final int maxLines;

  /// Minimum number of lines.
  final int? minLines;

  /// Optional leading icon.
  final IconData? prefixIcon;

  /// Whether the field accepts input.
  final bool enabled;

  /// Optional autofill hints.
  final Iterable<String>? autofillHints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return TextFormField(
      controller: controller,
      validator: validator,
      onChanged: onChanged,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: maxLines,
      minLines: minLines,
      enabled: enabled,
      autofillHints: autofillHints,
      style: theme.textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        prefixIcon: prefixIcon != null
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Icon(prefixIcon, size: 20),
              )
            : null,
      ),
    );
  }
}
