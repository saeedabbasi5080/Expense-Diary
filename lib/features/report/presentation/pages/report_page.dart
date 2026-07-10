import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kharjam/app/providers.dart';
import 'package:kharjam/core/constants/app_colors.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/features/report/domain/entities/category_summary_entity.dart';
import 'package:kharjam/features/report/domain/entities/daily_expense_entity.dart';
import 'package:kharjam/features/report/domain/usecases/report_usecases.dart'
    as report_uc;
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
  List<DailyExpenseEntity> _dailyExpenses = [];
  int _count = 0;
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

  Future<void> _loadData(ReportFilterState filter) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final (start, end) = _range(filter);
      final expenseRepo = ref.read(expenseRepositoryProvider);
      final getSummary = ref.read(getCategorySummaryUseCaseProvider);
      final getDaily = ref.read(getDailyExpensesUseCaseProvider);

      final expensesResult = await expenseRepo.getExpensesByDateRange(start, end);
      final summaryResult =
          await getSummary(report_uc.DateRangeParams(start: start, end: end));
      final dailyResult =
          await getDaily(report_uc.DateRangeParams(start: start, end: end));

      if (!mounted) return;

      setState(() {
        _count = expensesResult.getOrElse((_) => []).length;
        _categorySummary = summaryResult.getOrElse((_) => []);
        _dailyExpenses = dailyResult.getOrElse((_) => []);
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
    final now = Jalali.now();
    final start = await showPersianDatePicker(
      context: context,
      initialDate: now,
      firstDate: Jalali(1380, 1, 1),
      lastDate: now,
      helpText: AppStrings.fromDate,
    );
    if (start == null || !mounted) return;

    final end = await showPersianDatePicker(
      context: context,
      initialDate: start,
      firstDate: start,
      lastDate: now,
      helpText: AppStrings.toDate,
    );
    if (end == null || !mounted) return;

    ref.read(reportFilterProvider.notifier).setCustomRange(
          start.toDateTime(),
          end.toDateTime(),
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
    ref.listen<ReportFilterState>(reportFilterProvider, (previous, next) {
      if (previous != next) _loadData(next);
    });

    final filter = ref.watch(reportFilterProvider);
    final total = _categorySummary.fold<double>(0, (s, e) => s + e.amount);
    final days = _range(filter).$2.difference(_range(filter).$1).inDays + 1;
    final dailyAvg = days > 0 ? total / days : 0.0;
    final topCat = _categorySummary.isEmpty ? null : _categorySummary.first;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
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
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                          decoration: const BoxDecoration(
                            color: AppColors.surface,
                            border:
                                Border(bottom: BorderSide(color: AppColors.border)),
                          ),
                          child: const Text(
                            AppStrings.reportTitle,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: DateRangeFilter(
                            selected: filter.range,
                            onSelect: (r) =>
                                ref.read(reportFilterProvider.notifier).setRange(r),
                            onCustomTap: _pickCustomRange,
                          ),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                        sliver: SliverGrid(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 1.35,
                          ),
                          delegate: SliverChildListDelegate([
                            StatCard(
                              icon: Icons.receipt_long_outlined,
                              label: AppStrings.totalExpenses,
                              value: JalaliUtils.formatToman(total),
                              suffix: AppStrings.toman,
                            ),
                            StatCard(
                              icon: Icons.layers_outlined,
                              label: AppStrings.transactionCount,
                              value: JalaliUtils.toPersianDigits(_count),
                            ),
                            StatCard(
                              icon: Icons.trending_up_rounded,
                              label: AppStrings.dailyAverage,
                              value: JalaliUtils.formatToman(dailyAvg),
                              suffix: AppStrings.toman,
                            ),
                            StatCard(
                              icon: Icons.emoji_events_outlined,
                              label: AppStrings.topCategory,
                              value: topCat?.category.name ?? '—',
                              suffix: topCat != null
                                  ? '${JalaliUtils.formatToman(topCat.amount)} ${AppStrings.toman}'
                                  : null,
                            ),
                          ]),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0A000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  AppStrings.byCategory,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ExpensePieChart(
                                  data: _categorySummary,
                                  total: total,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0A000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  AppStrings.dailyTrend,
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                ExpenseLineChart(data: _dailyExpenses),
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
