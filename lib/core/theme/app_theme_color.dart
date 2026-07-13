import 'package:flutter/material.dart';

enum AppThemeColor {
  teal('teal', 'سبز آبی', Color(0xFF0D7377)),
  blue('blue', 'آبی', Color(0xFF2563EB)),
  pink('pink', 'صورتی', Color(0xFFDB2777)),
  green('green', 'سبز', Color(0xFF16A34A)),
  orange('orange', 'نارنجی', Color(0xFFEA580C));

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
