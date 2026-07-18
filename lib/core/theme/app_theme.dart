import 'package:flutter/material.dart';
import 'package:kharjam/core/theme/app_theme_color.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';

abstract final class AppTheme {
  static const _fontFamily = 'Vazirmatn';

  static ThemeData light(AppThemeColor color) => _build(color.seed, Brightness.light);

  static ThemeData dark(AppThemeColor color) => _build(color.seed, Brightness.dark);

  static ThemeData _build(Color seed, Brightness brightness) {
    // Keep the user's chosen seed as primary. fromSeed alone can mute pinks
    // toward dusty/brown tones in light mode.
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
      error: const Color(0xFFE63946),
    ).copyWith(
      primary: seed,
      onPrimary: Colors.white,
      primaryContainer: Color.alphaBlend(
        seed.withValues(alpha: brightness == Brightness.dark ? 0.28 : 0.16),
        brightness == Brightness.dark
            ? const Color(0xFF121212)
            : Colors.white,
      ),
    );
    final ui = AppUiColors.fromColorScheme(scheme);

    return ThemeData(
      useMaterial3: true,
      fontFamily: _fontFamily,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: ui.background,
      dividerColor: ui.border,
      extensions: [ui],
      appBarTheme: AppBarTheme(
        backgroundColor: ui.surface,
        foregroundColor: ui.foreground,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: ui.background,
        labelStyle: TextStyle(color: ui.mutedForeground),
        hintStyle: TextStyle(color: ui.mutedForeground),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: ui.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: ui.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: ui.primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: ui.foreground,
        contentTextStyle: TextStyle(color: ui.surface),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ui.primary,
          foregroundColor: ui.onPrimary,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: ui.primary,
        foregroundColor: ui.onPrimary,
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      cardTheme: CardThemeData(
        color: ui.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }
}
