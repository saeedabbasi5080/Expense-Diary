import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/shared/widgets/bottom_nav_bar.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: child,
      bottomNavigationBar: BottomNavBar(
        currentPath: location,
        onAddExpense: () => context.push('/add-expense'),
      ),
    );
  }
}
