import 'package:drift/drift.dart';

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  IntColumn get color => integer()();
  TextColumn get icon => text().nullable()();
  TextColumn get type => text().withDefault(const Constant('expense'))();
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();
  BoolColumn get isSynced => boolean().withDefault(const Constant(false))();
  IntColumn get lastModified => integer()();
  IntColumn get createdAt => integer()();
}
