import 'package:flutter/material.dart';

@immutable
class AppUiColors extends ThemeExtension<AppUiColors> {
  const AppUiColors({
    required this.primary,
    required this.onPrimary,
    required this.primarySoft,
    required this.secondary,
    required this.background,
    required this.foreground,
    required this.surface,
    required this.mutedForeground,
    required this.border,
    required this.danger,
  });

  final Color primary;
  final Color onPrimary;
  final Color primarySoft;
  final Color secondary;
  final Color background;
  final Color foreground;
  final Color surface;
  final Color mutedForeground;
  final Color border;
  final Color danger;

  factory AppUiColors.fromColorScheme(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    return AppUiColors(
      primary: scheme.primary,
      onPrimary: scheme.onPrimary,
      primarySoft: Color.alphaBlend(
        scheme.primary.withValues(alpha: isDark ? 0.22 : 0.12),
        scheme.surface,
      ),
      secondary: scheme.secondary,
      background: isDark
          ? scheme.surfaceContainerLowest
          : const Color(0xFFF8F9FA),
      foreground: scheme.onSurface,
      surface: scheme.surface,
      mutedForeground: scheme.onSurfaceVariant,
      border: scheme.outlineVariant,
      danger: scheme.error,
    );
  }

  @override
  AppUiColors copyWith({
    Color? primary,
    Color? onPrimary,
    Color? primarySoft,
    Color? secondary,
    Color? background,
    Color? foreground,
    Color? surface,
    Color? mutedForeground,
    Color? border,
    Color? danger,
  }) {
    return AppUiColors(
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySoft: primarySoft ?? this.primarySoft,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      foreground: foreground ?? this.foreground,
      surface: surface ?? this.surface,
      mutedForeground: mutedForeground ?? this.mutedForeground,
      border: border ?? this.border,
      danger: danger ?? this.danger,
    );
  }

  @override
  AppUiColors lerp(ThemeExtension<AppUiColors>? other, double t) {
    if (other is! AppUiColors) return this;
    return AppUiColors(
      primary: Color.lerp(primary, other.primary, t)!,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t)!,
      primarySoft: Color.lerp(primarySoft, other.primarySoft, t)!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      background: Color.lerp(background, other.background, t)!,
      foreground: Color.lerp(foreground, other.foreground, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      mutedForeground: Color.lerp(mutedForeground, other.mutedForeground, t)!,
      border: Color.lerp(border, other.border, t)!,
      danger: Color.lerp(danger, other.danger, t)!,
    );
  }
}

extension AppUiContext on BuildContext {
  AppUiColors get ui => Theme.of(this).extension<AppUiColors>()!;
}
