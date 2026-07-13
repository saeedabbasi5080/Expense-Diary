import 'package:flutter/material.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> launchExternalUrl(BuildContext context, String url) async {
  final uri = Uri.parse(url);
  if (!await canLaunchUrl(uri)) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.linkOpenFailed)),
    );
    return;
  }
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

Future<void> launchEmail(
  BuildContext context, {
  required String email,
  String? subject,
}) async {
  final uri = Uri(
    scheme: 'mailto',
    path: email,
    query: subject != null ? 'subject=${Uri.encodeComponent(subject)}' : null,
  );
  if (!await canLaunchUrl(uri)) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(AppStrings.emailOpenFailed)),
    );
    return;
  }
  await launchUrl(uri);
}
