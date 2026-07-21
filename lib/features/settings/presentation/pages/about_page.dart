import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/core/constants/nav_icons.dart';
import 'package:kharjam/core/constants/app_info.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/core/utils/url_utils.dart';
import 'package:kharjam/shared/widgets/safe_page_body.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  String _version = '...';

  @override
  void initState() {
    super.initState();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() => _version = info.version);
  }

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
          AppStrings.aboutApp,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafePageBody(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        children: [
          _HeroCard(version: _version),
          const SizedBox(height: 16),
          const _AboutCard(),
          const SizedBox(height: 12),
          const _FeaturesCard(),
          const SizedBox(height: 16),
          const _DeveloperCard(),
          const SizedBox(height: 16),
          _LinksCard(
            onContact: () => launchEmail(
              context,
              email: AppInfo.developerEmail,
              subject: AppStrings.appName,
            ),
            onGithub: () => launchExternalUrl(context, AppInfo.githubRepoUrl),
            onTelegram: () => launchExternalUrl(context, AppInfo.telegramUrl),
          ),
        ],
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.version});

  final String version;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      decoration: BoxDecoration(
        color: ui.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.asset(
              'assets/icon/app_icon.png',
              width: 72,
              height: 72,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            AppStrings.appName,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: ui.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${AppStrings.versionLabel} ${JalaliUtils.toPersianDigits(version)}',
            style: TextStyle(
              fontSize: 13,
              color: ui.mutedForeground,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.appTagline,
            style: TextStyle(
              fontSize: 14,
              color: ui.foreground,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _AboutCard extends StatelessWidget {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            AppStrings.aboutApp,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          const Text(
            AppStrings.aboutDescriptionSummary,
            style: TextStyle(fontSize: 14, height: 1.6),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          const _SubItemRow(text: AppStrings.aboutSimple),
          const SizedBox(height: 6),
          const _SubItemRow(text: AppStrings.aboutLightweight),
          const SizedBox(height: 6),
          const _SubItemRow(text: AppStrings.aboutNoComplexity),
        ],
      ),
    );
  }
}

class _FeaturesCard extends StatelessWidget {
  const _FeaturesCard();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const _FeatureRow(icon: Icons.wifi_off_rounded, text: AppStrings.aboutOffline),
          const SizedBox(height: 10),
          const _FeatureRow(
            icon: Icons.phone_android_rounded,
            text: AppStrings.aboutLocalData,
          ),
          const SizedBox(height: 10),
          const _FeatureRow(
            icon: Icons.person_off_outlined,
            text: AppStrings.aboutNoAccount,
          ),
        ],
      ),
    );
  }
}

class _DeveloperCard extends StatelessWidget {
  const _DeveloperCard();

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      child: Text(
        '${AppStrings.developer}: ${AppInfo.developerName}',
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}

class _LinksCard extends StatelessWidget {
  const _LinksCard({
    required this.onContact,
    required this.onGithub,
    required this.onTelegram,
  });

  final VoidCallback onContact;
  final VoidCallback onGithub;
  final VoidCallback onTelegram;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return _SectionCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          _LinkTile(
            icon: Icons.mail_outline_rounded,
            title: AppStrings.contactDeveloper,
            onTap: onContact,
          ),
          Divider(height: 1, color: ui.border),
          _LinkTile(
            icon: Icons.telegram,
            title: AppStrings.telegram,
            onTap: onTelegram,
          ),
          Divider(height: 1, color: ui.border),
          _LinkTile(
            icon: Icons.code_rounded,
            title: AppStrings.githubProject,
            onTap: onGithub,
          ),
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  const _LinkTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(icon, size: 22, color: ui.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Icon(
              NavIcons.forward,
              color: ui.mutedForeground,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

class _SubItemRow extends StatelessWidget {
  const _SubItemRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Text(
      '• $text',
      style: TextStyle(
        fontSize: 13,
        color: ui.mutedForeground,
        height: 1.4,
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: ui.primary),
        const SizedBox(width: 10),
        Text(
          text,
          style: TextStyle(fontSize: 13, color: ui.foreground),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ui.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }
}
