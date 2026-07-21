import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/constants/nav_icons.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/shared/widgets/safe_page_body.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;

    return Scaffold(
      backgroundColor: ui.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(NavIcons.back),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          AppStrings.settings,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafePageBody(
        child: ListView(
          padding: const EdgeInsets.all(20),
        children: [
          _SettingsTile(
            icon: Icons.palette_outlined,
            title: AppStrings.appearance,
            subtitle: AppStrings.settingsAppearanceSubtitle,
            onTap: () => context.push('/settings/theme'),
          ),
          const SizedBox(height: 10),
          _SettingsTile(
            icon: Icons.category_outlined,
            title: AppStrings.manageCategories,
            subtitle: AppStrings.settingsCategoriesSubtitle,
            onTap: () => context.push('/categories'),
          ),
          const SizedBox(height: 10),
          _SettingsTile(
            icon: Icons.info_outline_rounded,
            title: AppStrings.aboutApp,
            subtitle: AppStrings.settingsAboutSubtitle,
            onTap: () => context.push('/about'),
          ),
        ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;

    return Material(
      color: ui.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: ui.foreground.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ui.primarySoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: ui.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                        color: ui.foreground,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: ui.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                NavIcons.forward,
                color: ui.mutedForeground,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
