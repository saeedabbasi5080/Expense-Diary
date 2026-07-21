import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/constants/category_type.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/core/utils/persian_picker_utils.dart';
import 'package:kharjam/features/expense/presentation/widgets/expense_category_picker.dart';
import 'package:kharjam/features/transaction/presentation/providers/transaction_form_provider.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

class AddExpensePage extends ConsumerStatefulWidget {
  const AddExpensePage({
    super.key,
    this.editId,
    this.initialKind = TransactionKind.expense,
  });

  final int? editId;
  final TransactionKind initialKind;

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
    Future.microtask(() {
      ref.read(transactionFormProvider.notifier).reset(kind: widget.initialKind);
      if (widget.editId != null) {
        _loadTransaction(widget.editId!, widget.initialKind);
      }
    });
  }

  Future<void> _loadTransaction(int id, TransactionKind kind) async {
    await ref.read(transactionFormProvider.notifier).loadForEdit(
          kind: kind,
          id: id,
        );
    if (!mounted) return;
    final form = ref.read(transactionFormProvider);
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
    ref.read(transactionFormProvider.notifier).setAmount(digits);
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
    ref.read(transactionFormProvider.notifier).reset();
    context.pop();
  }

  String _title(TransactionFormState form, bool isEdit) {
    if (isEdit) {
      return form.kind == TransactionKind.income
          ? AppStrings.editIncome
          : AppStrings.editExpense;
    }
    return form.kind == TransactionKind.income
        ? AppStrings.addNewIncome
        : AppStrings.addNewExpense;
  }

  String _saveLabel(TransactionFormState form, bool isEdit) {
    if (isEdit) return AppStrings.saveChanges;
    return form.kind == TransactionKind.income
        ? AppStrings.saveIncome
        : AppStrings.saveExpense;
  }

  String _savedMessage(TransactionFormState form, bool isEdit) {
    if (isEdit) {
      return form.kind == TransactionKind.income
          ? AppStrings.incomeUpdated
          : AppStrings.expenseUpdated;
    }
    return form.kind == TransactionKind.income
        ? AppStrings.incomeSaved
        : AppStrings.expenseSaved;
  }

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final form = ref.watch(transactionFormProvider);
    final isEdit = widget.editId != null || form.isEditing;
    final isIncome = form.kind == TransactionKind.income;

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
              decoration: BoxDecoration(
                color: ui.surface,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.viewInsetsOf(context).bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SizedBox(height: 8),
                      Container(
                        width: 48,
                        height: 6,
                        decoration: BoxDecoration(
                          color: ui.border,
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
                                    _title(form, isEdit),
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
                            if (!isEdit) ...[
                              const SizedBox(height: 12),
                              SegmentedButton<TransactionKind>(
                                segments: const [
                                  ButtonSegment(
                                    value: TransactionKind.expense,
                                    label: Text(AppStrings.expense),
                                    icon: Icon(Icons.remove_circle_outline),
                                  ),
                                  ButtonSegment(
                                    value: TransactionKind.income,
                                    label: Text(AppStrings.income),
                                    icon: Icon(Icons.add_circle_outline),
                                  ),
                                ],
                                selected: {form.kind},
                                onSelectionChanged: (value) {
                                  ref
                                      .read(transactionFormProvider.notifier)
                                      .setKind(value.first);
                                },
                              ),
                            ],
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                AppStrings.amount,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: ui.mutedForeground,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _amountController,
                              keyboardType: TextInputType.number,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: isIncome
                                    ? const Color(0xFF16A34A)
                                    : ui.danger,
                              ),
                              decoration: InputDecoration(
                                hintText: '۰',
                                suffixText: AppStrings.toman,
                                suffixStyle: TextStyle(
                                  fontSize: 13,
                                  color: ui.mutedForeground,
                                ),
                              ),
                              onChanged: _onAmountChanged,
                            ),
                            const SizedBox(height: 20),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                AppStrings.category,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: ui.mutedForeground,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const CategoryGridPicker(),
                            const SizedBox(height: 20),
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                AppStrings.date,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: ui.mutedForeground,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            InkWell(
                              onTap: () async {
                                final picked =
                                    await PersianPickerUtils.showDatePicker(
                                  context,
                                  initialDate: Jalali.fromDateTime(
                                    form.date ?? DateTime.now(),
                                  ),
                                );
                                if (picked != null) {
                                  ref
                                      .read(transactionFormProvider.notifier)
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
                                  color: ui.background,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: ui.border),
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
                            Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                AppStrings.note,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: ui.mutedForeground,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextFormField(
                              controller: _noteController,
                              decoration: InputDecoration(
                                hintText: isIncome
                                    ? 'مثلاً حقوق ماه تیر'
                                    : AppStrings.notePlaceholder,
                              ),
                              onChanged: (v) => ref
                                  .read(transactionFormProvider.notifier)
                                  .setNote(v),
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
                                                .read(transactionFormProvider
                                                    .notifier)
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
                                                    _savedMessage(
                                                      form,
                                                      isEdit,
                                                    ),
                                                  ),
                                                ),
                                              );
                                              context.pop();
                                            }
                                          },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: isIncome
                                          ? const Color(0xFF16A34A)
                                          : ui.primary,
                                      minimumSize: const Size.fromHeight(56),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    child: form.isSaving
                                        ? SizedBox(
                                            width: 24,
                                            height: 24,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: ui.onPrimary,
                                            ),
                                          )
                                        : Text(
                                            _saveLabel(form, isEdit),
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
