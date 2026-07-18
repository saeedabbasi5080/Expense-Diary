import 'package:flutter/material.dart';

enum AppThemeColor {
  teal('teal', 'سبز آبی', Color(0xFF0D9488)),
  blue('blue', 'آبی', Color(0xFF2563EB)),
  pink('pink', 'صورتی', Color(0xFFEC4899)),
  green('green', 'سبز', Color(0xFF22C55E)),
  orange('orange', 'نارنجی', Color(0xFFF97316));

  const AppThemeColor(this.id, this.label, this.seed);

  final String id;
  final String label;
  final Color seed;

  static AppThemeColor fromId(String? id) {
    return AppThemeColor.values.firstWhere(
      (c) => c.id == id,
      orElse: () => AppThemeColor.teal,
    );
  }
}
