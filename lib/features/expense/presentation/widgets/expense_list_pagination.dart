import 'package:flutter/material.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/constants/nav_icons.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/core/utils/responsive_utils.dart';

const expensePageSizeOptions = [10, 25, 50, 100];

class ExpensePageSizeSelector extends StatelessWidget {
  const ExpensePageSizeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: ui.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: ui.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isDense: true,
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 12),
            color: ui.foreground,
            fontWeight: FontWeight.w600,
          ),
          items: expensePageSizeOptions
              .map(
                (size) => DropdownMenuItem(
                  value: size,
                  child: Text(
                    '${JalaliUtils.toPersianDigits(size)} ${AppStrings.itemsPerPage}',
                  ),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class ExpensePaginationBar extends StatelessWidget {
  const ExpensePaginationBar({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.pageSize,
    required this.onPageChanged,
  });

  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int pageSize;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final start = currentPage * pageSize + 1;
    final end = ((currentPage + 1) * pageSize).clamp(0, totalItems);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: ui.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ui.border),
      ),
      child: Column(
        children: [
          Text(
            '${AppStrings.showing} ${JalaliUtils.toPersianDigits(start)}–${JalaliUtils.toPersianDigits(end)} ${AppStrings.ofTotal} ${JalaliUtils.toPersianDigits(totalItems)}',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 11),
              color: ui.mutedForeground,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: currentPage > 0
                    ? () => onPageChanged(currentPage - 1)
                    : null,
                icon: const Icon(NavIcons.pagePrevious),
                tooltip: AppStrings.previousPage,
              ),
              ..._visiblePages(currentPage, totalPages).map((page) {
                final active = page == currentPage;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Material(
                    color: active ? ui.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      onTap: () => onPageChanged(page),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        child: Text(
                          JalaliUtils.toPersianDigits(page + 1),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: active ? ui.onPrimary : ui.foreground,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              IconButton(
                onPressed: currentPage < totalPages - 1
                    ? () => onPageChanged(currentPage + 1)
                    : null,
                icon: const Icon(NavIcons.pageNext),
                tooltip: AppStrings.nextPage,
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<int> _visiblePages(int current, int total) {
    if (total <= 5) return List.generate(total, (i) => i);
    final pages = <int>{current};
    if (current > 0) pages.add(current - 1);
    if (current < total - 1) pages.add(current + 1);
    pages.add(0);
    pages.add(total - 1);
    final sorted = pages.toList()..sort();
    return sorted.length > 5 ? sorted.sublist(0, 5) : sorted;
  }
}

/// Paginates [items] and clamps [currentPage] when the list shrinks.
({List<T> pageItems, int safePage, int totalPages}) paginateItems<T>({
  required List<T> items,
  required int pageSize,
  required int currentPage,
}) {
  if (items.isEmpty) {
    return (pageItems: <T>[], safePage: 0, totalPages: 0);
  }

  final totalPages = (items.length / pageSize).ceil();
  final safePage = currentPage.clamp(0, totalPages - 1);
  final start = safePage * pageSize;
  final end = (start + pageSize).clamp(0, items.length);
  return (
    pageItems: items.sublist(start, end),
    safePage: safePage,
    totalPages: totalPages,
  );
}
