import 'package:flutter/material.dart';

/// Wraps page body below an [AppBar], keeping content above the system nav bar.
class SafePageBody extends StatelessWidget {
  const SafePageBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SafeArea(top: false, child: child);
  }
}
