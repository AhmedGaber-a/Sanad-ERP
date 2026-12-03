import 'package:flutter/material.dart';

/// Strict light-only color palette from Section 11.4.
abstract final class AppColors {
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceBlue = Color(0xFFF5F9FF);
  static const Color surfaceMint = Color(0xFFF0FAF7);

  /// Allowed only for primary buttons, active tabs, and headings.
  static const Color primary = Color(0xFF3B82F6);

  // Status accents (foreground on soft light badge background)
  static const Color success = Color(0xFF10B981);
  static const Color successBg = Color(0xFFDCFCE7);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFFFEF3C7);

  static const Color error = Color(0xFFF43F5E);
  static const Color errorBg = Color(0xFFFFE4E6);

  static const Color info = Color(0xFF0EA5E9);
  static const Color infoBg = Color(0xFFE0F2FE);

  // Slate text colors (never pure black)
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);

  // Derived subtle hairlines and shadows from the same slate/primary tokens
  static Color get border => textSecondary.withValues(alpha: 0.18);
  static Color get softShadow => textPrimary.withValues(alpha: 0.05);
}
