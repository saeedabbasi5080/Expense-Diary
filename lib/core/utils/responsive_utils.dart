import 'package:flutter/material.dart';

/// Responsive layout helpers for different phone screen sizes.
abstract final class Responsive {
  static double screenWidth(BuildContext context) =>
      MediaQuery.sizeOf(context).width;

  static double screenHeight(BuildContext context) =>
      MediaQuery.sizeOf(context).height;

  /// Horizontal page padding — scales with screen width.
  static double horizontalPadding(BuildContext context) {
    final w = screenWidth(context);
    if (w < 340) return 12;
    if (w < 400) return 16;
    if (w > 600) return 32;
    return 20;
  }

  /// System navigation bar / gesture area inset.
  static double safeBottomInset(BuildContext context) =>
      MediaQuery.paddingOf(context).bottom;

  /// Bottom padding for scroll content on full-screen pages (no app bottom nav).
  static double pageScrollBottom(BuildContext context, {double extra = 20}) =>
      safeBottomInset(context) + extra;

  /// Bottom padding for scroll content inside [AppShell] (above app bottom nav).
  static double shellScrollBottom(BuildContext context, {double extra = 16}) =>
      extra;

  /// Alias kept for older call sites inside [AppShell].
  static double bottomNavPadding(BuildContext context) =>
      shellScrollBottom(context);

  /// Scale a fixed design value relative to a 390px-wide reference screen.
  static double scale(BuildContext context, double size) {
    final factor = (screenWidth(context) / 390).clamp(0.82, 1.18);
    return size * factor;
  }

  /// Responsive font size.
  static double fontSize(BuildContext context, double size) =>
      scale(context, size);

  static bool isSmallScreen(BuildContext context) => screenWidth(context) < 360;
}
