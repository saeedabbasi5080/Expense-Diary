import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kharjam/app/providers.dart';
import 'package:kharjam/core/constants/category_type.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/features/expense/domain/usecases/expense_usecases.dart';
import 'package:kharjam/features/income/domain/usecases/income_usecases.dart';

class TransactionFormState {
  const TransactionFormState({
    this.kind = TransactionKind.expense,
    this.editingId,
    this.amount = '',
    this.categoryId,
    this.note = '',
    this.date,
    this.isSaving = false,
  });

  final TransactionKind kind;
  final int? editingId;
  final String amount;
  final int? categoryId;
  final String note;
  final DateTime? date;
  final bool isSaving;

  bool get isEditing => editingId != null;

  TransactionFormState copyWith({
    TransactionKind? kind,
    int? editingId,
    String? amount,
    int? categoryId,
    String? note,
    DateTime? date,
    bool? isSaving,
    bool clearEditingId = false,
    bool clearCategoryId = false,
  }) {
    return TransactionFormState(
      kind: kind ?? this.kind,
      editingId: clearEditingId ? null : (editingId ?? this.editingId),
      amount: amount ?? this.amount,
      categoryId: clearCategoryId ? null : (categoryId ?? this.categoryId),
      note: note ?? this.note,
      date: date ?? this.date,
      isSaving: isSaving ?? this.isSaving,
    );
  }
}

class TransactionFormNotifier extends StateNotifier<TransactionFormState> {
  TransactionFormNotifier(
    this._addExpense,
    this._updateExpense,
    this._getExpenseById,
    this._addIncome,
    this._updateIncome,
    this._getIncomeById,
  ) : super(TransactionFormState(date: DateTime.now()));

  final AddExpenseUseCase _addExpense;
  final UpdateExpenseUseCase _updateExpense;
  final GetExpenseByIdUseCase _getExpenseById;
  final AddIncomeUseCase _addIncome;
  final UpdateIncomeUseCase _updateIncome;
  final GetIncomeByIdUseCase _getIncomeById;

  void setKind(TransactionKind kind) {
    state = state.copyWith(kind: kind, clearCategoryId: true);
  }

  void setAmount(String value) => state = state.copyWith(amount: value);
  void setCategoryId(int id) => state = state.copyWith(categoryId: id);
  void setNote(String value) => state = state.copyWith(note: value);
  void setDate(DateTime date) => state = state.copyWith(date: date);

  void reset({TransactionKind? kind}) {
    state = TransactionFormState(
      kind: kind ?? state.kind,
      date: DateTime.now(),
    );
  }

  Future<void> loadForEdit({
    required TransactionKind kind,
    required int id,
  }) async {
    if (kind == TransactionKind.expense) {
      final result = await _getExpenseById(id);
      result.fold((_) {}, (item) {
        state = TransactionFormState(
          kind: TransactionKind.expense,
          editingId: item.id,
          amount: item.amount.round().toString(),
          categoryId: item.categoryId,
          note: item.note ?? '',
          date: item.date,
        );
      });
      return;
    }

    final result = await _getIncomeById(id);
    result.fold((_) {}, (item) {
      state = TransactionFormState(
        kind: TransactionKind.income,
        editingId: item.id,
        amount: item.amount.round().toString(),
        categoryId: item.categoryId,
        note: item.note ?? '',
        date: item.date,
      );
    });
  }

  Future<String?> save() async {
    final digits = JalaliUtils.toAsciiDigits(state.amount);
    final amount = double.tryParse(digits);
    if (amount == null || amount <= 0) return 'مبلغ را وارد کنید';
    if (state.categoryId == null) return 'دسته‌بندی را انتخاب کنید';

    state = state.copyWith(isSaving: true);
    final note = state.note.trim().isEmpty ? null : state.note.trim();
    final date = state.date ?? DateTime.now();

    final result = state.kind == TransactionKind.expense
        ? await _saveExpense(amount, date, note)
        : await _saveIncome(amount, date, note);

    state = state.copyWith(isSaving: false);
    return result.fold((f) => f.message, (_) {
      reset(kind: state.kind);
      return null;
    });
  }

  Future<dynamic> _saveExpense(double amount, DateTime date, String? note) {
    if (state.isEditing) {
      return _updateExpense(
        UpdateExpenseParams(
          id: state.editingId!,
          categoryId: state.categoryId!,
          amount: amount,
          date: date,
          note: note,
        ),
      );
    }
    return _addExpense(
      AddExpenseParams(
        categoryId: state.categoryId!,
        amount: amount,
        date: date,
        note: note,
      ),
    );
  }

  Future<dynamic> _saveIncome(double amount, DateTime date, String? note) {
    if (state.isEditing) {
      return _updateIncome(
        UpdateIncomeParams(
          id: state.editingId!,
          categoryId: state.categoryId!,
          amount: amount,
          date: date,
          note: note,
        ),
      );
    }
    return _addIncome(
      AddIncomeParams(
        categoryId: state.categoryId!,
        amount: amount,
        date: date,
        note: note,
      ),
    );
  }
}

final transactionFormProvider =
    StateNotifierProvider<TransactionFormNotifier, TransactionFormState>((ref) {
  return TransactionFormNotifier(
    ref.watch(addExpenseUseCaseProvider),
    ref.watch(updateExpenseUseCaseProvider),
    ref.watch(getExpenseByIdUseCaseProvider),
    ref.watch(addIncomeUseCaseProvider),
    ref.watch(updateIncomeUseCaseProvider),
    ref.watch(getIncomeByIdUseCaseProvider),
  );
});

String categoryTypeForTransaction(TransactionKind kind) =>
    kind == TransactionKind.expense ? CategoryType.expense : CategoryType.income;
