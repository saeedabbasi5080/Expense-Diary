import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kharjam/app/providers.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/features/expense/domain/usecases/expense_usecases.dart';

class ExpenseFormState {
  const ExpenseFormState({
    this.editingId,
    this.amount = '',
    this.categoryId,
    this.note = '',
    this.date,
    this.isSaving = false,
  });

  final int? editingId;
  final String amount;
  final int? categoryId;
  final String note;
  final DateTime? date;
  final bool isSaving;

  bool get isEditing => editingId != null;

  ExpenseFormState copyWith({
    int? editingId,
    String? amount,
    int? categoryId,
    String? note,
    DateTime? date,
    bool? isSaving,
    bool clearEditingId = false,
  }) {
    return ExpenseFormState(
      editingId: clearEditingId ? null : (editingId ?? this.editingId),
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      note: note ?? this.note,
      date: date ?? this.date,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

class ExpenseFormNotifier extends StateNotifier<ExpenseFormState> {
  ExpenseFormNotifier(
    this._addExpense,
    this._updateExpense,
    this._getExpenseById,
  ) : super(ExpenseFormState(date: DateTime.now()));

  final AddExpenseUseCase _addExpense;
  final UpdateExpenseUseCase _updateExpense;
  final GetExpenseByIdUseCase _getExpenseById;

  void setAmount(String value) => state = state.copyWith(amount: value);
  void setCategoryId(int id) => state = state.copyWith(categoryId: id);
  void setNote(String value) => state = state.copyWith(note: value);
  void setDate(DateTime date) => state = state.copyWith(date: date);

  void reset() {
    state = ExpenseFormState(date: DateTime.now(), categoryId: state.categoryId);
  }

  Future<void> loadForEdit(int id) async {
    final result = await _getExpenseById(id);
    result.fold((_) {}, (expense) {
      state = ExpenseFormState(
        editingId: expense.id,
        amount: expense.amount.round().toString(),
        categoryId: expense.categoryId,
        note: expense.note ?? '',
        date: expense.date,
      );
    });
  }

  Future<String?> save() async {
    final digits = JalaliUtils.toAsciiDigits(state.amount);
    final amount = double.tryParse(digits);
    if (amount == null || amount <= 0) return 'مبلغ را وارد کنید';
    if (state.categoryId == null) return 'دسته‌بندی را انتخاب کنید';

    state = state.copyWith(isSaving: true);

    final result = state.isEditing
        ? await _updateExpense(
            UpdateExpenseParams(
              id: state.editingId!,
              categoryId: state.categoryId!,
              amount: amount,
              date: state.date ?? DateTime.now(),
              note: state.note.trim().isEmpty ? null : state.note.trim(),
            ),
          )
        : await _addExpense(
            AddExpenseParams(
              categoryId: state.categoryId!,
              amount: amount,
              date: state.date ?? DateTime.now(),
              note: state.note.trim().isEmpty ? null : state.note.trim(),
            ),
          );

    state = state.copyWith(isSaving: false);
    return result.fold((f) => f.message, (_) {
      reset();
      return null;
    });
  }
}

final expenseFormProvider =
    StateNotifierProvider<ExpenseFormNotifier, ExpenseFormState>((ref) {
  return ExpenseFormNotifier(
    ref.watch(addExpenseUseCaseProvider),
    ref.watch(updateExpenseUseCaseProvider),
    ref.watch(getExpenseByIdUseCaseProvider),
  );
});
