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
    Color(0xFFE63946),
    Color(0xFFFF6B35),
    Color(0xFFFF9F1C),
    Color(0xFFFFC300),
    Color(0xFF8AC926),
    Color(0xFF2EC4B6),
    Color(0xFF0D7377),
    Color(0xFF2A9DF4),
    Color(0xFF4361EE),
    Color(0xFF7209B7),
    Color(0xFF9B5DE5),
    Color(0xFFF15BB5),
    Color(0xFFE07A5F),
    Color(0xFF81B29A),
    Color(0xFF3D405B),
    Color(0xFF6C757D),
    Color(0xFFADB5BD),
    Color(0xFFBC6C25),
    Color(0xFF606C38),
    Color(0xFF283618),
  ];

  static const List<String> presetIcons = [
    '🍔', '🚗', '🛍', '🧾', '🎮', '📦', '☕', '🏠',
    '💊', '🎁', '📚', '✈️', '💼', '🐾', '🎵', '💪',
    '🍕', '🚌', '⛽', '🏥', '👕', '💇', '🎬', '🍎',
    '🧸', '🔧', '📱', '🌐', '💡', '🍰', '🏋️', '🎨',
    '🛒', '💳', '🏦', '🎓', '🧹', '🌿', '🍼', '🎯',
  ];
}
