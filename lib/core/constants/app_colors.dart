import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFF0D7377);
  static const Color primaryForeground = Colors.white;
  static const Color primarySoft = Color(0xFFE8F4F4);
  static const Color secondary = Color(0xFFFF9F1C);
  static const Color background = Color(0xFFF8F9FA);
  static const Color foreground = Color(0xFF1A1A2E);
  static const Color surface = Colors.white;
  static const Color mutedForeground = Color(0xFF6C757D);
  static const Color danger = Color(0xFFE63946);
  static const Color border = Color(0xFFE9ECEF);

  static const List<Color> presetColors = [
    Color(0xFFE11D48), // vivid red
    Color(0xFFFF4D00), // fiery orange-red
    Color(0xFFFF8A00), // bright orange
    Color(0xFFFFC400), // vivid amber
    Color(0xFF7CDB00), // lime
    Color(0xFF00C2A8), // teal
    Color(0xFF0D9488), // deep teal
    Color(0xFF1E90FF), // sky blue
    Color(0xFF3B5BFF), // indigo
    Color(0xFF7C3AED), // purple
    Color(0xFFA855F7), // violet
    Color(0xFFEC4899), // true pink
    Color(0xFFFF5C8A), // hot rose
    Color(0xFF14B8A6), // aqua sage
    Color(0xFF334155), // slate
    Color(0xFF64748B), // gray
    Color(0xFF94A3B8), // light gray
    Color(0xFFD97706), // warm amber-brown
    Color(0xFF65A30D), // olive
    Color(0xFF3F6212), // dark olive
  ];

  static const List<String> presetIcons = [
    '🍔', '🚗', '🛍', '🧾', '🎮', '📦', '☕', '🏠',
    '💊', '🎁', '📚', '✈️', '💼', '🐾', '🎵', '💪',
    '🍕', '🚌', '⛽', '🏥', '👕', '💇', '🎬', '🍎',
    '🧸', '🔧', '📱', '🌐', '💡', '🍰', '🏋️', '🎨',
    '🛒', '💳', '🏦', '🎓', '🧹', '🌿', '🍼', '🎯',
  ];
}
