import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentPath,
    required this.onAddExpense,
  });

  final String currentPath;
  final VoidCallback onAddExpense;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Container(
      decoration: BoxDecoration(
        color: ui.surface,
        border: Border(top: BorderSide(color: ui.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          child: Row(
            children: [
              Expanded(
                child: _NavItem(
                  label: AppStrings.home,
                  icon: Icons.home_rounded,
                  active: currentPath == '/home',
                  onTap: () => context.go('/home'),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Material(
                  elevation: 6,
                  shadowColor: ui.primary.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(16),
                  color: ui.primary,
                  child: InkWell(
                    onTap: onAddExpense,
                    borderRadius: BorderRadius.circular(16),
                    child: SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(Icons.add, color: ui.onPrimary, size: 28),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: _NavItem(
                  label: AppStrings.report,
                  icon: Icons.pie_chart_rounded,
                  active: currentPath == '/report',
                  onTap: () => context.go('/report'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 64,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? ui.primarySoft : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              size: 22,
              color: active ? ui.primary : ui.mutedForeground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? ui.primary : ui.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
