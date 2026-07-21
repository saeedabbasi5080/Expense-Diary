import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/app/providers.dart';
import 'package:kharjam/core/constants/nav_icons.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/constants/category_type.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';
import 'package:kharjam/features/category/presentation/widgets/category_form_sheet.dart';
import 'package:kharjam/shared/widgets/safe_page_body.dart';

class CategoryManagementPage extends ConsumerStatefulWidget {
  const CategoryManagementPage({super.key});

  @override
  ConsumerState<CategoryManagementPage> createState() =>
      _CategoryManagementPageState();
}

class _CategoryManagementPageState extends ConsumerState<CategoryManagementPage> {
  var _selectedType = CategoryType.expense;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final categoriesAsync = ref.watch(categoriesStreamProvider);

    return Scaffold(
      backgroundColor: ui.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(NavIcons.back),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          AppStrings.manageCategories,
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: SafePageBody(
        child: categoriesAsync.when(
          data: (categories) {
            final filtered =
                categories.where((c) => c.type == _selectedType).toList();
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: CategoryType.expense,
                        label: Text(AppStrings.expenseCategories),
                      ),
                      ButtonSegment(
                        value: CategoryType.income,
                        label: Text(AppStrings.incomeCategories),
                      ),
                    ],
                    selected: {_selectedType},
                    onSelectionChanged: (value) {
                      setState(() => _selectedType = value.first);
                    },
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.all(20),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) => _CategoryTile(
                      category: filtered[index],
                      onEdit: filtered[index].isDefault
                          ? null
                          : () => showCategoryFormSheet(
                                context: context,
                                category: filtered[index],
                              ),
                      onDelete: filtered[index].isDefault
                          ? null
                          : () => _confirmDeleteCategory(
                                context,
                                ref,
                                filtered[index].id,
                              ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  child: FilledButton.icon(
                    onPressed: () => showCategoryFormSheet(
                      context: context,
                      categoryType: _selectedType,
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text(AppStrings.addCategory),
                    style: FilledButton.styleFrom(
                      backgroundColor: ui.primary,
                      minimumSize: const Size.fromHeight(56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text(e.toString())),
        ),
      ),
    );
  }

  Future<void> _confirmDeleteCategory(
    BuildContext context,
    WidgetRef ref,
    int id,
  ) async {
    final ui = context.ui;
    final message = _selectedType == CategoryType.income
        ? AppStrings.deleteCategoryMessageIncome
        : AppStrings.deleteCategoryMessage;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.deleteCategoryTitle),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: ui.danger),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final result = await ref.read(deleteCategoryUseCaseProvider)(id);
    if (!context.mounted) return;
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message)),
      ),
      (_) => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.deleted)),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.category,
    this.onEdit,
    this.onDelete,
  });

  final CategoryEntity category;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ui.surface,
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
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: category.color.withValues(alpha: 0.13),
              shape: BoxShape.circle,
            ),
            child: Text(category.icon, style: const TextStyle(fontSize: 20)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                if (category.isDefault)
                  Text(
                    AppStrings.defaultCategory,
                    style: TextStyle(fontSize: 11, color: ui.mutedForeground),
                  ),
              ],
            ),
          ),
          if (category.isDefault)
            Icon(Icons.lock_outline, size: 18, color: ui.mutedForeground)
          else ...[
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined, size: 20),
              color: ui.primary,
              tooltip: AppStrings.edit,
            ),
            IconButton(
              onPressed: onDelete,
              icon: Icon(Icons.delete_outline, color: ui.danger),
              tooltip: AppStrings.delete,
            ),
          ],
        ],
      ),
    );
  }
}
