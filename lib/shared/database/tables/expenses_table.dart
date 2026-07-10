import 'package:drift/drift.dart';
import 'package:kharjam/shared/database/tables/categories_table.dart';

class Expenses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId =>
      integer().references(Categories, #id, onDelete: KeyAction.restrict)();
  RealColumn get amount => real()();
  IntColumn get date => integer()();
  TextColumn get note => text().nullable()();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  IntColumn get lastModified => integer()();
  IntColumn get createdAt => integer()();
}
