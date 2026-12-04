import 'package:flutter/material.dart';

/// Standard border radius tokens across the application.
abstract final class AppRadius {
  /// 8px small radius.
  static const double sm = 8;

  /// 12px medium radius.
  static const double md = 12;

  /// 16px large radius.
  static const double lg = 16;

  /// 24px extra-large radius.
  static const double xl = 24;

  /// Full pill radius.
  static const double full = 999;

  /// [BorderRadius] for medium cards and inputs.
  static final BorderRadius mdBorder = BorderRadius.circular(md);

  /// [BorderRadius] for large containers and sheets.
  static final BorderRadius lgBorder = BorderRadius.circular(lg);

  /// [BorderRadius] for pill buttons and chips.
  static final BorderRadius fullBorder = BorderRadius.circular(full);
}
