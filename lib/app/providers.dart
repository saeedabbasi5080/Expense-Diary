import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kharjam/features/category/data/datasources/category_local_datasource.dart';
import 'package:kharjam/features/category/data/repositories/category_repository_impl.dart';
import 'package:kharjam/features/category/domain/repositories/category_repository.dart';
import 'package:kharjam/features/category/domain/usecases/category_usecases.dart';
import 'package:kharjam/features/expense/data/datasources/expense_local_datasource.dart';
import 'package:kharjam/features/expense/data/repositories/expense_repository_impl.dart';
import 'package:kharjam/features/expense/domain/entities/expense_entity.dart';
import 'package:kharjam/features/expense/domain/repositories/expense_repository.dart';
import 'package:kharjam/features/expense/domain/usecases/expense_usecases.dart';
import 'package:kharjam/features/income/data/datasources/income_local_datasource.dart';
import 'package:kharjam/features/income/data/repositories/income_repository_impl.dart';
import 'package:kharjam/features/income/domain/entities/income_entity.dart';
import 'package:kharjam/features/income/domain/repositories/income_repository.dart';
import 'package:kharjam/features/income/domain/usecases/income_usecases.dart';
import 'package:kharjam/features/report/data/repositories/report_repository_impl.dart';
import 'package:kharjam/features/report/domain/repositories/report_repository.dart';
import 'package:kharjam/features/report/domain/usecases/report_usecases.dart';
import 'package:kharjam/shared/database/database.dart';

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final databaseInitProvider = FutureProvider<void>((ref) async {
  await ref.watch(databaseProvider).initialize();
});

final categoryLocalDataSourceProvider = Provider<CategoryLocalDataSource>((ref) {
  return CategoryLocalDataSource(ref.watch(databaseProvider));
});

final expenseLocalDataSourceProvider = Provider<ExpenseLocalDataSource>((ref) {
  return ExpenseLocalDataSource(ref.watch(databaseProvider));
});

final incomeLocalDataSourceProvider = Provider<IncomeLocalDataSource>((ref) {
  return IncomeLocalDataSource(ref.watch(databaseProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepositoryImpl(ref.watch(categoryLocalDataSourceProvider));
});

final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepositoryImpl(ref.watch(expenseLocalDataSourceProvider));
});

final incomeRepositoryProvider = Provider<IncomeRepository>((ref) {
  return IncomeRepositoryImpl(ref.watch(incomeLocalDataSourceProvider));
});

final reportRepositoryProvider = Provider<ReportRepository>((ref) {
  return ReportRepositoryImpl(
    ref.watch(databaseProvider),
    ref.watch(categoryLocalDataSourceProvider),
  );
});

// Use cases — categories
final getCategoriesUseCaseProvider = Provider(
  (ref) => GetCategoriesUseCase(ref.watch(categoryRepositoryProvider)),
);
final addCategoryUseCaseProvider = Provider(
  (ref) => AddCategoryUseCase(ref.watch(categoryRepositoryProvider)),
);
final deleteCategoryUseCaseProvider = Provider(
  (ref) => DeleteCategoryUseCase(ref.watch(categoryRepositoryProvider)),
);
final updateCategoryUseCaseProvider = Provider(
  (ref) => UpdateCategoryUseCase(ref.watch(categoryRepositoryProvider)),
);

// Use cases — expenses
final getExpensesUseCaseProvider = Provider(
  (ref) => GetExpensesUseCase(ref.watch(expenseRepositoryProvider)),
);
final addExpenseUseCaseProvider = Provider(
  (ref) => AddExpenseUseCase(ref.watch(expenseRepositoryProvider)),
);
final updateExpenseUseCaseProvider = Provider(
  (ref) => UpdateExpenseUseCase(ref.watch(expenseRepositoryProvider)),
);
final getExpenseByIdUseCaseProvider = Provider(
  (ref) => GetExpenseByIdUseCase(ref.watch(expenseRepositoryProvider)),
);
final deleteExpenseUseCaseProvider = Provider(
  (ref) => DeleteExpenseUseCase(ref.watch(expenseRepositoryProvider)),
);
final getExpensesByDateRangeUseCaseProvider = Provider(
  (ref) => GetExpensesByDateRangeUseCase(ref.watch(expenseRepositoryProvider)),
);
final getExpensesByCategoryAndDateRangeUseCaseProvider = Provider(
  (ref) => GetExpensesByCategoryAndDateRangeUseCase(
    ref.watch(expenseRepositoryProvider),
  ),
);

// Use cases — incomes
final getIncomesUseCaseProvider = Provider(
  (ref) => GetIncomesUseCase(ref.watch(incomeRepositoryProvider)),
);
final addIncomeUseCaseProvider = Provider(
  (ref) => AddIncomeUseCase(ref.watch(incomeRepositoryProvider)),
);
final updateIncomeUseCaseProvider = Provider(
  (ref) => UpdateIncomeUseCase(ref.watch(incomeRepositoryProvider)),
);
final getIncomeByIdUseCaseProvider = Provider(
  (ref) => GetIncomeByIdUseCase(ref.watch(incomeRepositoryProvider)),
);
final deleteIncomeUseCaseProvider = Provider(
  (ref) => DeleteIncomeUseCase(ref.watch(incomeRepositoryProvider)),
);

// Use cases — reports
final getExpenseCategorySummaryUseCaseProvider = Provider(
  (ref) => GetExpenseCategorySummaryUseCase(ref.watch(reportRepositoryProvider)),
);
final getIncomeCategorySummaryUseCaseProvider = Provider(
  (ref) => GetIncomeCategorySummaryUseCase(ref.watch(reportRepositoryProvider)),
);
final getBalanceSummaryUseCaseProvider = Provider(
  (ref) => GetBalanceSummaryUseCase(ref.watch(reportRepositoryProvider)),
);
final getDailyExpensesUseCaseProvider = Provider(
  (ref) => GetDailyExpensesUseCase(ref.watch(reportRepositoryProvider)),
);

// Reactive streams
final categoriesStreamProvider = StreamProvider((ref) {
  ref.watch(databaseInitProvider);
  return ref.watch(categoryRepositoryProvider).watchCategories();
});

final expensesStreamProvider = StreamProvider((ref) {
  ref.watch(databaseInitProvider);
  return ref.watch(expenseRepositoryProvider).watchExpenses();
});

final incomesStreamProvider = StreamProvider((ref) {
  ref.watch(databaseInitProvider);
  return ref.watch(incomeRepositoryProvider).watchIncomes();
});

final categoryExpensesStreamProvider =
    StreamProvider.family<List<ExpenseEntity>, CategoryDateRangeParams>(
  (ref, params) {
    ref.watch(databaseInitProvider);
    return ref
        .watch(expenseRepositoryProvider)
        .watchExpensesByDateRangeAndCategory(
          params.start,
          params.end,
          params.categoryId,
        );
  },
);

final categoryIncomesStreamProvider =
    StreamProvider.family<List<IncomeEntity>, CategoryDateRangeParams>(
  (ref, params) {
    ref.watch(databaseInitProvider);
    return ref.watch(incomeRepositoryProvider).watchIncomesByDateRangeAndCategory(
          params.start,
          params.end,
          params.categoryId,
        );
  },
);
