import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/app/theme_provider.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/constants/nav_icons.dart';
import 'package:kharjam/core/theme/app_theme_color.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/core/theme/theme_settings_repository.dart';
import 'package:kharjam/shared/widgets/safe_page_body.dart';

class ThemeSettingsPage extends ConsumerWidget {
  const ThemeSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = context.ui;
    final settings = ref.watch(themeSettingsProvider).value ?? ThemeSettings.defaults;

    return Scaffold(
      backgroundColor: ui.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(NavIcons.back),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          AppStrings.appearance,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafePageBody(
        child: ListView(
          padding: const EdgeInsets.all(20),
        children: [
          _SectionCard(
            title: AppStrings.themeMode,
            child: SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  label: Text(AppStrings.lightMode),
                  icon: Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: Text(AppStrings.darkMode),
                  icon: Icon(Icons.dark_mode_outlined),
                ),
              ],
              selected: {settings.themeMode},
              onSelectionChanged: (value) {
                ref.read(themeSettingsProvider.notifier).setThemeMode(value.first);
              },
            ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: AppStrings.themeColor,
            subtitle: AppStrings.themeColorHint,
            child: Wrap(
              spacing: 14,
              runSpacing: 14,
              alignment: WrapAlignment.center,
              children: AppThemeColor.values.map((color) {
                final selected = settings.color == color;
                return _ColorOption(
                  color: color,
                  selected: selected,
                  onTap: () =>
                      ref.read(themeSettingsProvider.notifier).setColor(color),
                );
              }).toList(),
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _ColorOption extends StatelessWidget {
  const _ColorOption({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final AppThemeColor color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;

    return Semantics(
      label: color.label,
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          width: 72,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: selected ? 54 : 48,
                height: selected ? 54 : 48,
                decoration: BoxDecoration(
                  color: color.seed,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? ui.foreground : Colors.transparent,
                    width: selected ? 3 : 0,
                  ),
                  boxShadow: selected
                      ? [
                          BoxShadow(
                            color: color.seed.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: selected
                    ? const Icon(Icons.check_rounded, color: Colors.white)
                    : null,
              ),
              const SizedBox(height: 8),
              Text(
                color.label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? ui.foreground : ui.mutedForeground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.child,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ui.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: ui.foreground.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: ui.foreground,
            ),
            textAlign: TextAlign.center,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 6),
            Text(
              subtitle!,
              style: TextStyle(
                fontSize: 12,
                color: ui.mutedForeground,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
