import 'package:flutter/material.dart';
import 'package:kharjam/core/constants/app_colors.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/features/category/presentation/widgets/category_icon_groups.dart';

class CategoryLivePreview extends StatelessWidget {
  const CategoryLivePreview({
    super.key,
    required this.name,
    required this.icon,
    required this.color,
  });

  final String name;
  final String icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final displayName = name.trim().isEmpty ? AppStrings.categoryNamePlaceholder : name.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ui.background,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ui.border),
      ),
      child: Column(
        children: [
          Text(
            AppStrings.categoryPreview,
            style: TextStyle(
              fontSize: 12,
              color: ui.mutedForeground,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(icon, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  displayName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Text(icon, style: const TextStyle(fontSize: 28)),
          ),
        ],
      ),
    );
  }
}

class CategoryColorPickerRow extends StatelessWidget {
  const CategoryColorPickerRow({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final Color selected;
  final ValueChanged<Color> onSelected;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: Alignment.centerRight,
          child: Text(
            AppStrings.color,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 56,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: AppColors.presetColors.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final color = AppColors.presetColors[index];
              final isSelected = color.toARGB32() == selected.toARGB32();
              return GestureDetector(
                onTap: () => onSelected(color),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: isSelected ? 52 : 48,
                  height: isSelected ? 52 : 48,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? ui.foreground : Colors.transparent,
                      width: isSelected ? 3 : 0,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.withValues(alpha: 0.45),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check_rounded, color: Colors.white, size: 22)
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class CategoryIconPickerGrid extends StatelessWidget {
  const CategoryIconPickerGrid({
    super.key,
    required this.selectedIcon,
    required this.selectedColor,
    required this.onSelected,
  });

  final String selectedIcon;
  final Color selectedColor;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          alignment: Alignment.centerRight,
          child: Text(
            AppStrings.icon,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 12),
        for (final entry in CategoryIconGroups.groups.entries) ...[
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              entry.key,
              style: TextStyle(
                fontSize: 12,
                color: ui.mutedForeground,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 8),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1,
            ),
            itemCount: entry.value.length,
            itemBuilder: (context, index) {
              final icon = entry.value[index];
              return _IconCell(
                icon: icon,
                isSelected: icon == selectedIcon,
                accentColor: selectedColor,
                onTap: () => onSelected(icon),
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _IconCell extends StatelessWidget {
  const _IconCell({
    required this.icon,
    required this.isSelected,
    required this.accentColor,
    required this.onTap,
  });

  final String icon;
  final bool isSelected;
  final Color accentColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected
                ? accentColor.withValues(alpha: 0.14)
                : ui.background,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? accentColor : ui.border,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Text(
            icon,
            style: TextStyle(fontSize: isSelected ? 26 : 24),
          ),
        ),
      ),
    );
  }
}
