import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/category_dao.dart';
import 'daos/expense_dao.dart';
import 'tables/categories_table.dart';
import 'tables/expenses_table.dart';

part 'database.g.dart';

@DriftDatabase(
  tables: [Categories, Expenses],
  daos: [CategoryDao, ExpenseDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 1;

  Future<void> initialize() async {
    await categoryDao.seedDefaults();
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
