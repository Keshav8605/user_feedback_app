import '../constants/app_strings.dart';

/// Input validation helpers for the feedback collection flow.
abstract final class Validators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _phoneRegex = RegExp(r'^\+?[0-9\s\-()]{7,18}$');

  /// Validates a reporter's full name (minimum 2 characters).
  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return AppStrings.nameRequired;
    if (trimmed.length < 2) return AppStrings.nameTooShort;
    return null;
  }

  /// Validates an email address.
  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return AppStrings.emailRequired;
    if (!_emailRegex.hasMatch(trimmed)) return AppStrings.emailInvalid;
    return null;
  }

  /// Validates an optional phone number (empty is allowed).
  static String? validateOptionalPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (!_phoneRegex.hasMatch(trimmed)) return AppStrings.phoneInvalid;
    return null;
  }

  /// Validates a bug title (5..100 characters).
  static String? validateBugTitle(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return AppStrings.bugTitleRequired;
    if (trimmed.length < 5) return AppStrings.bugTitleTooShort;
    if (trimmed.length > 100) return AppStrings.bugTitleTooLong;
    return null;
  }

  /// Validates a bug description (20..1000 characters).
  static String? validateBugDescription(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return AppStrings.bugDescriptionRequired;
    if (trimmed.length < 20) return AppStrings.bugDescriptionTooShort;
    if (trimmed.length > 1000) return AppStrings.bugDescriptionTooLong;
    return null;
  }
}
