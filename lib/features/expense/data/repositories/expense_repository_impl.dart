import 'package:fpdart/fpdart.dart';
import 'package:kharjam/core/errors/exceptions.dart';
import 'package:kharjam/core/errors/failures.dart';
import 'package:kharjam/features/expense/data/datasources/expense_local_datasource.dart';
import 'package:kharjam/features/expense/domain/entities/expense_entity.dart';
import 'package:kharjam/features/expense/domain/repositories/expense_repository.dart';

class ExpenseRepositoryImpl implements ExpenseRepository {
  ExpenseRepositoryImpl(this._dataSource);
  final ExpenseLocalDataSource _dataSource;

  @override
  Stream<List<ExpenseEntity>> watchExpenses() => _dataSource.watchExpenses();

  @override
  Future<Either<Failure, List<ExpenseEntity>>> getExpenses() async {
    try {
      return right(await _dataSource.getExpenses());
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, ExpenseEntity>> addExpense({
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    try {
      return right(await _dataSource.addExpense(
        categoryId: categoryId,
        amount: amount,
        date: date,
        note: note,
      ));
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, void>> deleteExpense(int id) async {
    try {
      await _dataSource.deleteExpense(id);
      return right(null);
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, ExpenseEntity>> updateExpense({
    required int id,
    required int categoryId,
    required double amount,
    required DateTime date,
    String? note,
  }) async {
    try {
      return right(await _dataSource.updateExpense(
        id: id,
        categoryId: categoryId,
        amount: amount,
        date: date,
        note: note,
      ));
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, ExpenseEntity>> getExpenseById(int id) async {
    try {
      return right(await _dataSource.getById(id));
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Stream<List<ExpenseEntity>> watchExpensesByDateRange(
    DateTime start,
    DateTime end,
  ) =>
      _dataSource.watchByDateRange(start, end);

  @override
  Future<Either<Failure, List<ExpenseEntity>>> getExpensesByDateRange(
    DateTime start,
    DateTime end,
  ) async {
    try {
      return right(await _dataSource.getByDateRange(start, end));
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Stream<List<ExpenseEntity>> watchExpensesByDateRangeAndCategory(
    DateTime start,
    DateTime end,
    int categoryId,
  ) =>
      _dataSource.watchByDateRangeAndCategory(start, end, categoryId);

  @override
  Future<Either<Failure, List<ExpenseEntity>>> getExpensesByDateRangeAndCategory(
    DateTime start,
    DateTime end,
    int categoryId,
  ) async {
    try {
      return right(
        await _dataSource.getByDateRangeAndCategory(start, end, categoryId),
      );
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }

  @override
  Future<Either<Failure, List<ExpenseEntity>>> getUnsyncedExpenses() async {
    try {
      return right(await _dataSource.getUnsynced());
    } on CacheException catch (e) {
      return left(CacheFailure(e.message));
    }
  }
}
