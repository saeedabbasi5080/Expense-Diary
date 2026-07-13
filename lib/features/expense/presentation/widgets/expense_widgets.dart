import 'package:flutter/material.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';
import 'package:kharjam/features/expense/domain/entities/expense_entity.dart';

class ExpenseTile extends StatelessWidget {
  const ExpenseTile({
    super.key,
    required this.expense,
    required this.category,
    this.onEdit,
    this.onDelete,
  });

  final ExpenseEntity expense;
  final CategoryEntity category;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Material(
      color: ui.surface,
      borderRadius: BorderRadius.circular(16),
      elevation: 0,
      shadowColor: const Color(0x0A000000),
      child: InkWell(
        onTap: onEdit,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.13),
                  shape: BoxShape.circle,
                ),
                child: Text(category.icon, style: const TextStyle(fontSize: 22)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      category.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (expense.note != null && expense.note!.isNotEmpty)
                      Text(
                        expense.note!,
                        style: TextStyle(
                          fontSize: 12,
                          color: ui.mutedForeground,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 2),
                    Text(
                      JalaliUtils.formatJalaliDate(expense.date),
                      style: TextStyle(
                        fontSize: 11,
                        color: ui.mutedForeground,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    JalaliUtils.formatToman(expense.amount),
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                      color: ui.danger,
                    ),
                  ),
                  Text(
                    AppStrings.toman,
                    style: TextStyle(
                      fontSize: 10,
                      color: ui.mutedForeground,
                    ),
                  ),
                ],
              ),
              if (onEdit != null || onDelete != null)
                PopupMenuButton<String>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: ui.mutedForeground,
                    size: 20,
                  ),
                  onSelected: (value) {
                    if (value == 'edit') onEdit?.call();
                    if (value == 'delete') onDelete?.call();
                  },
                  itemBuilder: (context) => [
                    if (onEdit != null)
                      const PopupMenuItem(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 18),
                            SizedBox(width: 8),
                            Text(AppStrings.edit),
                          ],
                        ),
                      ),
                    if (onDelete != null)
                      PopupMenuItem(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline, size: 18, color: ui.danger),
                            const SizedBox(width: 8),
                            Text(AppStrings.delete, style: TextStyle(color: ui.danger)),
                          ],
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
