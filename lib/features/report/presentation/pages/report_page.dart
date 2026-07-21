import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/app/providers.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/constants/category_type.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/core/utils/persian_picker_utils.dart';
import 'package:kharjam/core/utils/responsive_utils.dart';
import 'package:kharjam/features/report/domain/entities/balance_summary_entity.dart';
import 'package:kharjam/features/report/domain/entities/category_summary_entity.dart';
import 'package:kharjam/features/report/domain/usecases/report_usecases.dart'
    as report_uc;
import 'package:kharjam/features/report/presentation/models/category_report_args.dart';
import 'package:kharjam/features/report/presentation/providers/report_provider.dart';
import 'package:kharjam/features/report/presentation/widgets/report_widgets.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';

class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({super.key});

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  List<CategorySummaryEntity> _categorySummary = [];
  BalanceSummaryEntity? _balanceSummary;
  var _loading = true;
  String? _error;

  (DateTime, DateTime) _range(ReportFilterState filter) {
    if (filter.range == ReportRange.custom &&
        filter.customStart != null &&
        filter.customEnd != null) {
      return (
        JalaliUtils.startOfDay(filter.customStart!),
        JalaliUtils.endOfDay(filter.customEnd!),
      );
    }
    final key = switch (filter.range) {
      ReportRange.today => 'today',
      ReportRange.week => 'week',
      ReportRange.month => 'month',
      ReportRange.year => 'year',
      ReportRange.custom => 'month',
    };
    return (JalaliUtils.rangeStart(key), JalaliUtils.endOfDay(DateTime.now()));
  }

  String _rangeLabel(ReportFilterState filter) {
    if (filter.range == ReportRange.custom &&
        filter.customStart != null &&
        filter.customEnd != null) {
      return '${JalaliUtils.formatJalaliShort(filter.customStart!)} — ${JalaliUtils.formatJalaliShort(filter.customEnd!)}';
    }
    return switch (filter.range) {
      ReportRange.today => AppStrings.today,
      ReportRange.week => AppStrings.thisWeek,
      ReportRange.month => AppStrings.thisMonth,
      ReportRange.year => AppStrings.thisYear,
      ReportRange.custom => AppStrings.customRange,
    };
  }

  void _openCategoryReport(
    CategorySummaryEntity item,
    ReportFilterState filter,
    double grandTotal,
  ) {
    if (filter.viewKind == ReportViewKind.balance) return;
    final (start, end) = _range(filter);
    final pct = grandTotal > 0 ? (item.amount / grandTotal) * 100 : 0.0;
    context.push(
      '/report/category/${item.category.id}',
      extra: CategoryReportArgs(
        start: start,
        end: end,
        totalAmount: item.amount,
        percent: pct,
        rangeLabel: _rangeLabel(filter),
        kind: filter.viewKind == ReportViewKind.income
            ? TransactionKind.income
            : TransactionKind.expense,
      ),
    );
  }

  Future<void> _loadData(ReportFilterState filter) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final (start, end) = _range(filter);
      final params = report_uc.DateRangeParams(start: start, end: end);

      if (filter.viewKind == ReportViewKind.balance) {
        final result =
            await ref.read(getBalanceSummaryUseCaseProvider)(params);
        if (!mounted) return;
        setState(() {
          _balanceSummary = result.getOrElse(
            (_) => const BalanceSummaryEntity(
              totalIncome: 0,
              totalExpense: 0,
              balance: 0,
              expenseRatio: 0,
            ),
          );
          _categorySummary = [];
          _loading = false;
        });
        return;
      }

      final useCase = filter.viewKind == ReportViewKind.income
          ? ref.read(getIncomeCategorySummaryUseCaseProvider)
          : ref.read(getExpenseCategorySummaryUseCaseProvider);
      final summaryResult = await useCase(params);

      if (!mounted) return;
      setState(() {
        _categorySummary = summaryResult.getOrElse((_) => []);
        _balanceSummary = null;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _pickCustomRange() async {
    final filter = ref.read(reportFilterProvider);
    final now = Jalali.now();

    JalaliRange? initialRange;
    if (filter.customStart != null && filter.customEnd != null) {
      initialRange = JalaliRange(
        start: Jalali.fromDateTime(filter.customStart!),
        end: Jalali.fromDateTime(filter.customEnd!),
      );
    } else {
      initialRange = JalaliRange(
        start: Jalali(now.year, now.month, 1),
        end: now,
      );
    }

    final picked = await PersianPickerUtils.showDateRangePicker(
      context,
      initialDateRange: initialRange,
    );
    if (picked?.start == null || picked?.end == null || !mounted) return;

    ref.read(reportFilterProvider.notifier).setCustomRange(
          picked!.start.toDateTime(),
          picked.end.toDateTime(),
        );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData(ref.read(reportFilterProvider));
    });
  }

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    ref.listen<ReportFilterState>(reportFilterProvider, (previous, next) {
      if (previous != next) _loadData(next);
    });

    final filter = ref.watch(reportFilterProvider);
    final total = _categorySummary.fold<double>(0, (s, e) => s + e.amount);
    final hPad = Responsive.horizontalPadding(context);
    final bottomPad = Responsive.shellScrollBottom(context);
    final isIncome = filter.viewKind == ReportViewKind.income;

    return Scaffold(
      backgroundColor: ui.background,
      body: SafeArea(
        bottom: false,
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : _error != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(_error!, textAlign: TextAlign.center),
                    ),
                  )
                : CustomScrollView(
                    slivers: [
                      SliverToBoxAdapter(
                        child: Container(
                          width: double.infinity,
                          padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 16),
                          decoration: BoxDecoration(
                            color: ui.surface,
                            border: Border(
                              bottom: BorderSide(color: ui.border),
                            ),
                          ),
                          child: Text(
                            AppStrings.reportTitleAll,
                            style: TextStyle(
                              fontSize: Responsive.fontSize(context, 20),
                              fontWeight: FontWeight.w800,
                              color: ui.primary,
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
                          child: ReportViewKindFilter(
                            selected: filter.viewKind,
                            onSelect: (kind) => ref
                                .read(reportFilterProvider.notifier)
                                .setViewKind(kind),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: DateRangeFilter(
                            selected: filter.range,
                            onSelect: (r) => ref
                                .read(reportFilterProvider.notifier)
                                .setRange(r),
                            onCustomTap: _pickCustomRange,
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(hPad, 0, hPad, bottomPad),
                          child: Container(
                            padding:
                                EdgeInsets.all(Responsive.scale(context, 20)),
                            decoration: BoxDecoration(
                              color: ui.surface,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0A000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: filter.viewKind == ReportViewKind.balance
                                ? BalanceReportCard(
                                    summary: _balanceSummary,
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        isIncome
                                            ? AppStrings.byIncomeCategory
                                            : AppStrings.byCategory,
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize:
                                              Responsive.fontSize(context, 14),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        AppStrings.tapCategoryForDetails,
                                        style: TextStyle(
                                          fontSize:
                                              Responsive.fontSize(context, 12),
                                          color: ui.mutedForeground,
                                        ),
                                      ),
                                      SizedBox(
                                        height: Responsive.scale(context, 16),
                                      ),
                                      ExpenseCategoryReport(
                                        data: _categorySummary,
                                        total: total,
                                        isIncome: isIncome,
                                        onCategoryTap: (item) =>
                                            _openCategoryReport(
                                          item,
                                          filter,
                                          total,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
