import 'package:flutter/material.dart';

/// Exact SecondStitch color system from Figma & brand specification.
abstract final class AppColors {
  static const Color primaryBackground = Color(0xFFF7F4EF);
  static const Color secondaryBackground = Color(0xFFE8DFD3);
  static const Color primaryText = Color(0xFF2B1915);
  static const Color secondaryText = Color(0xFF8F8982);
  static const Color accent = Color(0xFFB7AA9A);
  static const Color cardBackground = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE9E2D9);
  static const Color softBackground = Color(0xFFF1ECE5);

  /// Subtle terracotta used in Figma Profile "Sign out" and validation states.
  static const Color error = Color(0xFF8A5148);
  static const Color success = Color(0xFF4F6A56);
  static const Color imageWarmPlaceholder = Color(0xFFD7C9B9);
}
