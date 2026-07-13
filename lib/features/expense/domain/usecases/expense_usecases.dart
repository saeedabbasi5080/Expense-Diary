import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/core/usecases/usecase.dart';
import 'package:kharjam/features/expense/domain/entities/expense_entity.dart';
import 'package:kharjam/features/expense/domain/repositories/expense_repository.dart';

class GetExpensesUseCase implements UseCase<List<ExpenseEntity>, NoParams> {
  GetExpensesUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, List<ExpenseEntity>>> call(NoParams params) =>
      _repository.getExpenses();
}

class AddExpenseParams {
  const AddExpenseParams({
    required this.categoryId,
    required this.amount,
    required this.date,
    this.note,
  });

  final int categoryId;
  final double amount;
  final DateTime date;
  final String? note;
}

class AddExpenseUseCase implements UseCase<ExpenseEntity, AddExpenseParams> {
  AddExpenseUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, ExpenseEntity>> call(AddExpenseParams params) =>
      _repository.addExpense(
        categoryId: params.categoryId,
        amount: params.amount,
        date: params.date,
        note: params.note,
      );
}

class DeleteExpenseUseCase implements UseCase<void, int> {
  DeleteExpenseUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, void>> call(int params) =>
      _repository.deleteExpense(params);
}

class UpdateExpenseParams {
  const UpdateExpenseParams({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.date,
    this.note,
  });

  final int id;
  final int categoryId;
  final double amount;
  final DateTime date;
  final String? note;
}

class UpdateExpenseUseCase implements UseCase<ExpenseEntity, UpdateExpenseParams> {
  UpdateExpenseUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, ExpenseEntity>> call(UpdateExpenseParams params) =>
      _repository.updateExpense(
        id: params.id,
        categoryId: params.categoryId,
        amount: params.amount,
        date: params.date,
        note: params.note,
      );
}

class GetExpenseByIdUseCase implements UseCase<ExpenseEntity, int> {
  GetExpenseByIdUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, ExpenseEntity>> call(int params) =>
      _repository.getExpenseById(params);
}

class DateRangeParams {
  const DateRangeParams({required this.start, required this.end});
  final DateTime start;
  final DateTime end;
}

class GetExpensesByDateRangeUseCase
    implements UseCase<List<ExpenseEntity>, DateRangeParams> {
  GetExpensesByDateRangeUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, List<ExpenseEntity>>> call(DateRangeParams params) =>
      _repository.getExpensesByDateRange(params.start, params.end);
}

class CategoryDateRangeParams {
  const CategoryDateRangeParams({
    required this.categoryId,
    required this.start,
    required this.end,
  });

  final int categoryId;
  final DateTime start;
  final DateTime end;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategoryDateRangeParams &&
          categoryId == other.categoryId &&
          start == other.start &&
          end == other.end;

  @override
  int get hashCode => Object.hash(categoryId, start, end);
}

class GetExpensesByCategoryAndDateRangeUseCase
    implements UseCase<List<ExpenseEntity>, CategoryDateRangeParams> {
  GetExpensesByCategoryAndDateRangeUseCase(this._repository);
  final ExpenseRepository _repository;

  @override
  Future<Either<Failure, List<ExpenseEntity>>> call(
    CategoryDateRangeParams params,
  ) =>
      _repository.getExpensesByDateRangeAndCategory(
        params.start,
        params.end,
        params.categoryId,
      );
}
