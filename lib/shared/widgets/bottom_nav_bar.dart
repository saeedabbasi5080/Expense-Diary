import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/core/constants/app_colors.dart';
import 'package:kharjam/core/constants/app_strings.dart';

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
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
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
                  shadowColor: AppColors.primary.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(16),
                  color: AppColors.primary,
                  child: InkWell(
                    onTap: onAddExpense,
                    borderRadius: BorderRadius.circular(16),
                    child: const SizedBox(
                      width: 56,
                      height: 56,
                      child: Icon(Icons.add, color: Colors.white, size: 28),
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
              color: active ? AppColors.primarySoft : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              icon,
              size: 22,
              color: active ? AppColors.primary : AppColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: active ? AppColors.primary : AppColors.mutedForeground,
            ),
          ),
        ],
      ),
    );
  }
}
