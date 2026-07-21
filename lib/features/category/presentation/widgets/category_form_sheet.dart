import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kharjam/app/providers.dart';
import 'package:kharjam/core/constants/app_colors.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/constants/category_type.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';
import 'package:kharjam/features/category/domain/usecases/category_usecases.dart';
import 'package:kharjam/features/category/presentation/widgets/category_picker_widgets.dart';

Future<CategoryEntity?> showCategoryFormSheet({
  required BuildContext context,
  CategoryEntity? category,
  String? categoryType,
}) {
  return showModalBottomSheet<CategoryEntity>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _CategoryFormSheet(
      category: category,
      categoryType: category?.type ?? categoryType ?? CategoryType.expense,
    ),
  );
}

class _CategoryFormSheet extends ConsumerStatefulWidget {
  const _CategoryFormSheet({
    this.category,
    required this.categoryType,
  });

  final CategoryEntity? category;
  final String categoryType;

  @override
  ConsumerState<_CategoryFormSheet> createState() => _CategoryFormSheetState();
}

class _CategoryFormSheetState extends ConsumerState<_CategoryFormSheet> {
  late final TextEditingController _nameController;
  late Color _selectedColor;
  late String _selectedIcon;
  var _saving = false;

  bool get _isEdit => widget.category != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.category?.name ?? '');
    _selectedColor = widget.category?.color ?? AppColors.presetColors.first;
    _selectedIcon = widget.category?.icon ?? AppColors.presetIcons.first;
    _nameController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.enterCategoryName)),
      );
      return;
    }

    setState(() => _saving = true);

    final result = _isEdit
        ? await ref.read(updateCategoryUseCaseProvider)(
            UpdateCategoryParams(
              id: widget.category!.id,
              name: name,
              colorValue: _selectedColor.toARGB32(),
              icon: _selectedIcon,
            ),
          )
        : await ref.read(addCategoryUseCaseProvider)(
            AddCategoryParams(
              name: name,
              colorValue: _selectedColor.toARGB32(),
              icon: _selectedIcon,
              type: widget.categoryType,
            ),
          );

    if (!mounted) return;
    setState(() => _saving = false);

    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message)),
      ),
      (saved) {
        Navigator.pop(context, saved);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isEdit ? AppStrings.categoryUpdated : AppStrings.categoryAdded,
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.9;

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Container(
        height: sheetHeight,
        decoration: BoxDecoration(
          color: ui.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: ui.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _isEdit ? AppStrings.editCategory : AppStrings.newCategory,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                    tooltip: AppStrings.cancel,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                children: [
                  CategoryLivePreview(
                    name: _nameController.text,
                    icon: _selectedIcon,
                    color: _selectedColor,
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _nameController,
                    textAlign: TextAlign.right,
                    decoration: InputDecoration(
                      labelText: AppStrings.categoryName,
                      hintText: AppStrings.categoryNamePlaceholder,
                      filled: true,
                      fillColor: ui.background,
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  CategoryColorPickerRow(
                    selected: _selectedColor,
                    onSelected: (c) => setState(() => _selectedColor = c),
                  ),
                  const SizedBox(height: 24),
                  CategoryIconPickerGrid(
                    selectedIcon: _selectedIcon,
                    selectedColor: _selectedColor,
                    onSelected: (icon) => setState(() => _selectedIcon = icon),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                8,
                20,
                MediaQuery.paddingOf(context).bottom + 16,
              ),
              child: FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  backgroundColor: ui.primary,
                  minimumSize: const Size.fromHeight(56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: _saving
                    ? SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: ui.onPrimary,
                        ),
                      )
                    : Text(
                        _isEdit ? AppStrings.saveChanges : AppStrings.addCategory,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
