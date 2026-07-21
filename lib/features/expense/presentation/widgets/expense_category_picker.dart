import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kharjam/app/providers.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';
import 'package:kharjam/features/category/presentation/widgets/category_form_sheet.dart';
import 'package:kharjam/features/transaction/presentation/providers/transaction_form_provider.dart';

class CategoryGridPicker extends ConsumerWidget {
  const CategoryGridPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesStreamProvider);
    final form = ref.watch(transactionFormProvider);
    final categoryType = categoryTypeForTransaction(form.kind);
    final filteredProvider = categories.whenData(
      (cats) => cats.where((c) => c.type == categoryType).toList(),
    );

    return filteredProvider.when(
      data: (cats) {
        final selectedId = form.categoryId ?? (cats.isEmpty ? null : cats.first.id);
        if (cats.isNotEmpty && form.categoryId == null) {
          Future.microtask(
            () => ref.read(transactionFormProvider.notifier).setCategoryId(cats.first.id),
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
          itemCount: cats.length + 1,
          itemBuilder: (context, index) {
            if (index == cats.length) {
              return _AddCategoryGridCell(
                onTap: () async {
                  final created = await showCategoryFormSheet(
                    context: context,
                    categoryType: categoryType,
                  );
                  if (created == null || !context.mounted) return;
                  ref.read(transactionFormProvider.notifier).setCategoryId(created.id);
                },
              );
            }

            final cat = cats[index];
            return _CategoryGridCell(
              category: cat,
              isSelected: cat.id == selectedId,
              onTap: () =>
                  ref.read(transactionFormProvider.notifier).setCategoryId(cat.id),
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

class _AddCategoryGridCell extends StatelessWidget {
  const _AddCategoryGridCell({required this.onTap});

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
            Container(
              width: 50,
              height: 50,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: ui.primarySoft,
                shape: BoxShape.circle,
                border: Border.all(
                  color: ui.primary.withValues(alpha: 0.45),
                  width: 1.5,
                ),
              ),
              child: Icon(
                Icons.add_rounded,
                color: ui.primary,
                size: 28,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              AppStrings.newCategoryShort,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 11,
                height: 1.25,
                fontWeight: FontWeight.w600,
                color: ui.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
