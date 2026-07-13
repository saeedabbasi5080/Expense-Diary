import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/features/expense/domain/entities/expense_entity.dart';

abstract class ExpenseRepository {
  Stream<List<ExpenseEntity>> watchExpenses();
  Future<Either<Failure, List<ExpenseEntity>>> getExpenses();
  Future<Either<Failure, ExpenseEntity>> addExpense({
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  });
  Future<Either<Failure, void>> deleteExpense(int id);
  Future<Either<Failure, ExpenseEntity>> updateExpense({
    required int id,
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  });
  Future<Either<Failure, ExpenseEntity>> getExpenseById(int id);
  Stream<List<ExpenseEntity>> watchExpensesByDateRange(DateTime start, DateTime end);
  Future<Either<Failure, List<ExpenseEntity>>> getExpensesByDateRange(
    DateTime start,
    DateTime end,
  );
  Stream<List<ExpenseEntity>> watchExpensesByDateRangeAndCategory(
    DateTime start,
    DateTime end,
    int categoryId,
  );
  Future<Either<Failure, List<ExpenseEntity>>> getExpensesByDateRangeAndCategory(
    DateTime start,
    DateTime end,
    int categoryId,
  );
  Future<Either<Failure, List<ExpenseEntity>>> getUnsyncedExpenses();
}
