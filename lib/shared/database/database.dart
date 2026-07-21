import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/category_dao.dart';
import 'daos/expense_dao.dart';
import 'daos/income_dao.dart';
import 'tables/categories_table.dart';
import 'tables/expenses_table.dart';
import 'tables/incomes_table.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [Categories, Expenses, Incomes],
  daos: [CategoryDao, ExpenseDao, IncomeDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (m) async {
        await m.createAll();
        await categoryDao.seedDefaults();
        await categoryDao.seedIncomeDefaults();
      },
      onUpgrade: (m, from, to) async {
        if (from < 2) {
          await m.addColumn(categories, categories.type);
          await m.createTable(incomes);
          await categoryDao.seedIncomeDefaults();
        }
      },
    );
  }

  Future<void> initialize() async {
    await categoryDao.seedDefaults();
    await categoryDao.seedIncomeDefaults();
  }
}

QueryExecutor _openConnection() {
  return driftDatabase(
    name: 'kharjam',
    web: DriftWebOptions(
      sqlite3Wasm: Uri.parse('sqlite3.wasm'),
      driftWorker: Uri.parse('drift_worker.js'),
    ),
  );
}
