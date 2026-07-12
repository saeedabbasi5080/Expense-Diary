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

  /// Bottom padding to clear the bottom navigation bar + system inset.
  static double bottomNavPadding(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return bottomInset + 88;
  }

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
