import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kharjam/app/providers.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';
import 'package:kharjam/features/expense/presentation/providers/expense_form_provider.dart';

/// Icon grid for quick category pick (Wallet / Spendee / Material icon-button pattern).
class CategoryGridPicker extends ConsumerWidget {
  const CategoryGridPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesStreamProvider);
    final form = ref.watch(expenseFormProvider);

    return categories.when(
      data: (cats) {
        if (cats.isEmpty) return const SizedBox.shrink();

        final selectedId = form.categoryId ?? cats.first.id;
        if (form.categoryId == null) {
          Future.microtask(
            () => ref.read(expenseFormProvider.notifier).setCategoryId(cats.first.id),
          );
        }

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: 14,
            crossAxisSpacing: 10,
            childAspectRatio: 0.82,
          ),
          itemCount: cats.length,
          itemBuilder: (context, index) {
            final cat = cats[index];
            return _CategoryGridCell(
              category: cat,
              isSelected: cat.id == selectedId,
              onTap: () =>
                  ref.read(expenseFormProvider.notifier).setCategoryId(cat.id),
            );
          },
        );
      },
      loading: () => const SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _CategoryGridCell extends StatelessWidget {
  const _CategoryGridCell({
    required this.category,
    required this.isSelected,
    required this.onTap,
  });

  final CategoryEntity category;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: isSelected ? 54 : 50,
              height: isSelected ? 54 : 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? category.color.withValues(alpha: 0.16)
                    : ui.background,
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? category.color : ui.border,
                  width: isSelected ? 2.5 : 1,
                ),
                boxShadow: isSelected
                    ? [
                        BoxShadow(
                          color: category.color.withValues(alpha: 0.25),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : null,
              ),
              child: Text(
                category.icon,
                style: TextStyle(fontSize: isSelected ? 26 : 24),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              category.name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                height: 1.25,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? category.color : ui.foreground,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
