import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kharjam/core/theme/app_theme.dart';
import 'package:kharjam/core/theme/app_theme_color.dart';
import 'package:kharjam/core/theme/theme_settings_repository.dart';

final themeSettingsRepositoryProvider = Provider(
  (ref) => ThemeSettingsRepository(),
);

final themeSettingsProvider =
    AsyncNotifierProvider<ThemeSettingsNotifier, ThemeSettings>(
  ThemeSettingsNotifier.new,
);

class ThemeSettingsNotifier extends AsyncNotifier<ThemeSettings> {
  @override
  Future<ThemeSettings> build() async {
    return ref.read(themeSettingsRepositoryProvider).load();
  }

  Future<void> setColor(AppThemeColor color) async {
    final current = state.value ?? ThemeSettings.defaults;
    final next = current.copyWith(color: color);
    state = AsyncData(next);
    await ref.read(themeSettingsRepositoryProvider).save(next);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final current = state.value ?? ThemeSettings.defaults;
    final next = current.copyWith(themeMode: mode);
    state = AsyncData(next);
    await ref.read(themeSettingsRepositoryProvider).save(next);
  }
}

final appLightThemeProvider = Provider<ThemeData>((ref) {
  final settings = ref.watch(themeSettingsProvider).value ?? ThemeSettings.defaults;
  return AppTheme.light(settings.color);
});

final appDarkThemeProvider = Provider<ThemeData>((ref) {
  final settings = ref.watch(themeSettingsProvider).value ?? ThemeSettings.defaults;
  return AppTheme.dark(settings.color);
});

final appThemeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(themeSettingsProvider).value?.themeMode ?? ThemeMode.light;
});
