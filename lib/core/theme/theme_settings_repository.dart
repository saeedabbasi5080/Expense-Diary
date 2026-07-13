import 'package:flutter/material.dart';
import 'package:kharjam/core/theme/app_theme_color.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeSettings {
  const ThemeSettings({
    required this.color,
    required this.themeMode,
  });

  final AppThemeColor color;
  final ThemeMode themeMode;

  ThemeSettings copyWith({
    AppThemeColor? color,
    ThemeMode? themeMode,
  }) {
    return ThemeSettings(
      color: color ?? this.color,
      themeMode: themeMode ?? this.themeMode,
    );
  }

  static const defaults = ThemeSettings(
    color: AppThemeColor.teal,
    themeMode: ThemeMode.light,
  );
}

class ThemeSettingsRepository {
  static const _colorKey = 'theme_color';
  static const _modeKey = 'theme_mode';

  Future<ThemeSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final color = AppThemeColor.fromId(prefs.getString(_colorKey));
    final modeName = prefs.getString(_modeKey);
    final themeMode = switch (modeName) {
      'dark' => ThemeMode.dark,
      _ => ThemeMode.light,
    };
    return ThemeSettings(color: color, themeMode: themeMode);
  }

  Future<void> save(ThemeSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_colorKey, settings.color.id);
    await prefs.setString(
      _modeKey,
      settings.themeMode == ThemeMode.dark ? 'dark' : 'light',
    );
  }
}
