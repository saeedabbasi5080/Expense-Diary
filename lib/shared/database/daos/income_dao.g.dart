// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_dao.dart';

// ignore_for_file: type=lint
mixin _$IncomeDaoMixin on DatabaseAccessor<AppDatabase> {
  $IncomesTable get incomes => attachedDatabase.incomes;
  $CategoriesTable get categories => attachedDatabase.categories;
  IncomeDaoManager get managers => IncomeDaoManager(this);
}

class IncomeDaoManager {
  final _$IncomeDaoMixin _db;
  IncomeDaoManager(this._db);
  $$IncomesTableTableManager get incomes =>
      $$IncomesTableTableManager(_db.attachedDatabase, _db.incomes);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
}
