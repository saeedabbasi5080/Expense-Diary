import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/core/constants/app_colors.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/features/expense/presentation/providers/expense_form_provider.dart';
import 'package:kharjam/features/expense/presentation/widgets/expense_widgets.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

class AddExpensePage extends ConsumerStatefulWidget {
  const AddExpensePage({super.key, this.editId});

  final int? editId;

  @override
  ConsumerState<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends ConsumerState<AddExpensePage> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  var _initialized = false;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController();
    _noteController = TextEditingController();
    if (widget.editId != null) {
      Future.microtask(() => _loadExpense(widget.editId!));
    }
  }

  Future<void> _loadExpense(int id) async {
    await ref.read(expenseFormProvider.notifier).loadForEdit(id);
    if (!mounted) return;
    final form = ref.read(expenseFormProvider);
    _amountController.text = form.amount.isEmpty
        ? ''
        : JalaliUtils.formatToman(int.parse(form.amount));
    _noteController.text = form.note;
    setState(() => _initialized = true);
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onAmountChanged(String value) {
    final digits = JalaliUtils.toAsciiDigits(value);
    ref.read(expenseFormProvider.notifier).setAmount(digits);
    final formatted =
        digits.isEmpty ? '' : JalaliUtils.formatToman(int.parse(digits));
    if (_amountController.text != formatted) {
      _amountController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  void _close() {
    ref.read(expenseFormProvider.notifier).reset();
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final form = ref.watch(expenseFormProvider);
    final isEdit = widget.editId != null || form.isEditing;

    if (isEdit && !_initialized && widget.editId != null) {
      return const Scaffold(
        backgroundColor: Colors.black54,
        body: Center(child: CircularProgressIndicator(color: Colors.white)),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black54,
      body: GestureDetector(
        onTap: _close,
        child: GestureDetector(
          onTap: () {},
          child: Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.92,
              ),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        width: 48,
                        height: 6,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                          Row(
                            children: [
                              IconButton(
                                onPressed: _close,
                                icon: const Icon(Icons.close_rounded),
                                tooltip: AppStrings.cancel,
                              ),
                              Expanded(
                                child: Text(
                                  isEdit
                                      ? AppStrings.editExpense
                                      : AppStrings.addNewExpense,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 48),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              AppStrings.amount,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.mutedForeground,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _amountController,
                            keyboardType: TextInputType.number,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: const InputDecoration(
                              hintText: '۰',
                              suffixText: AppStrings.toman,
                              suffixStyle: TextStyle(
                                fontSize: 13,
                                color: AppColors.mutedForeground,
                              ),
                            ),
                            onChanged: _onAmountChanged,
                          ),
                          const SizedBox(height: 20),
                          const Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              AppStrings.category,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.mutedForeground,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          const CategoryChipPicker(),
                          const SizedBox(height: 20),
                          const Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              AppStrings.date,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.mutedForeground,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          InkWell(
                            onTap: () async {
                              final picked = await showPersianDatePicker(
                                context: context,
                                initialDate: Jalali.fromDateTime(
                                  form.date ?? DateTime.now(),
                                ),
                                firstDate: Jalali(1380, 1, 1),
                                lastDate: Jalali.now(),
                              );
                              if (picked != null) {
                                ref
                                    .read(expenseFormProvider.notifier)
                                    .setDate(picked.toDateTime());
                              }
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.background,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Text(
                                JalaliUtils.formatJalaliDate(
                                  form.date ?? DateTime.now(),
                                ),
                                textAlign: TextAlign.right,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              AppStrings.note,
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.mutedForeground,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _noteController,
                            decoration: const InputDecoration(
                              hintText: AppStrings.notePlaceholder,
                            ),
                            onChanged: (v) =>
                                ref.read(expenseFormProvider.notifier).setNote(v),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: form.isSaving ? null : _close,
                                  style: OutlinedButton.styleFrom(
                                    minimumSize: const Size.fromHeight(56),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: const Text(AppStrings.cancel),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                flex: 2,
                                child: FilledButton(
                                  onPressed: form.isSaving
                                      ? null
                                      : () async {
                                          final err = await ref
                                              .read(expenseFormProvider.notifier)
                                              .save();
                                          if (!context.mounted) return;
                                          if (err != null) {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(content: Text(err)),
                                            );
                                          } else {
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              SnackBar(
                                                content: Text(
                                                  isEdit
                                                      ? AppStrings.expenseUpdated
                                                      : AppStrings.expenseSaved,
                                                ),
                                              ),
                                            );
                                            context.pop();
                                          }
                                        },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    minimumSize: const Size.fromHeight(56),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: form.isSaving
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          isEdit
                                              ? AppStrings.saveChanges
                                              : AppStrings.saveExpense,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }
}
