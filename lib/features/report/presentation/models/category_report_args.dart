import 'package:kharjam/core/constants/category_type.dart';

/// Navigation args for category drill-down from the report page.
class CategoryReportArgs {
  const CategoryReportArgs({
    required this.start,
    required this.end,
    required this.totalAmount,
    required this.percent,
    required this.rangeLabel,
    this.kind = TransactionKind.expense,
  });

  final DateTime start;
  final DateTime end;
  final double totalAmount;
  final double percent;
  final String rangeLabel;
  final TransactionKind kind;
}
