import 'package:flutter/material.dart';

/// Semantic and brand color palette for light and dark themes.
abstract final class AppColors {
  /// Primary deep indigo/violet brand color.
  static const Color primary = Color(0xFF4F46E5);

  /// Lighter indigo for dark mode primary.
  static const Color primaryLight = Color(0xFF818CF8);

  /// Secondary violet accent.
  static const Color secondary = Color(0xFF7C3AED);

  /// Tertiary teal accent for positive states.
  static const Color success = Color(0xFF10B981);

  /// Warning amber color.
  static const Color warning = Color(0xFFF59E0B);

  /// Error rose/red color.
  static const Color error = Color(0xFFEF4444);

  // Light theme neutrals
  /// Soft neutral light background.
  static const Color lightBackground = Color(0xFFF8FAFC);

  /// Light surface / card color.
  static const Color lightSurface = Color(0xFFFFFFFF);

  /// Subtle light surface container.
  static const Color lightSurfaceVariant = Color(0xFFF1F5F9);

  /// Primary text color on light surfaces.
  static const Color lightOnSurface = Color(0xFF0F172A);

  /// Secondary text color on light surfaces.
  static const Color lightOnSurfaceMuted = Color(0xFF64748B);

  /// Light border / outline color.
  static const Color lightOutline = Color(0xFFE2E8F0);

  // Dark theme neutrals
  /// Deep slate dark background.
  static const Color darkBackground = Color(0xFF0B0F19);

  /// Dark surface / card color.
  static const Color darkSurface = Color(0xFF131A2A);

  /// Elevated dark surface container.
  static const Color darkSurfaceVariant = Color(0xFF1E293B);

  /// Primary text color on dark surfaces.
  static const Color darkOnSurface = Color(0xFFF8FAFC);

  /// Secondary text color on dark surfaces.
  static const Color darkOnSurfaceMuted = Color(0xFF94A3B8);

  /// Dark border / outline color.
  static const Color darkOutline = Color(0xFF283548);
}
