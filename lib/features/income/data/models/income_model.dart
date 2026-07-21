import 'package:kharjam/features/income/domain/entities/income_entity.dart';
import 'package:kharjam/shared/database/database.dart';

extension IncomeModelX on Income {
  IncomeEntity toEntity() => IncomeEntity(
        id: id,
        categoryId: categoryId,
        amount: amount,
        date: DateTime.fromMillisecondsSinceEpoch(date),
        note: note,
        isSynced: isSynced,
        lastModified: lastModified,
        createdAt: createdAt,
      );
}
