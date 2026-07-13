import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/app/providers.dart';
import 'package:kharjam/core/constants/app_colors.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/core/utils/responsive_utils.dart';
import 'package:kharjam/features/expense/presentation/widgets/expense_widgets.dart';

const _pageSizeOptions = [10, 25, 50, 100];

class ExpenseListPage extends ConsumerStatefulWidget {
  const ExpenseListPage({super.key});

  @override
  ConsumerState<ExpenseListPage> createState() => _ExpenseListPageState();
}

class _ExpenseListPageState extends ConsumerState<ExpenseListPage> {
  int _pageSize = 10;
  int _currentPage = 0;

  Future<void> _confirmDeleteExpense(
    BuildContext context,
    WidgetRef ref,
    int id,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(AppStrings.deleteExpenseTitle),
        content: const Text(AppStrings.deleteExpenseMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final result = await ref.read(deleteExpenseUseCaseProvider)(id);
    if (!context.mounted) return;
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(f.message)),
      ),
      (_) => ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.deleted)),
      ),
    );
  }

  void _setPageSize(int size) {
    setState(() {
      _pageSize = size;
      _currentPage = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final expensesAsync = ref.watch(expensesStreamProvider);
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final hPad = Responsive.horizontalPadding(context);
    final bottomPad = Responsive.bottomNavPadding(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 16),
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  border: Border(bottom: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppStrings.appName,
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context, 20),
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.push('/categories'),
                      icon: const Icon(Icons.settings_outlined),
                      color: AppColors.mutedForeground,
                      tooltip: AppStrings.manageCategories,
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(hPad),
                child: _MonthSummaryCard(expensesAsync: expensesAsync),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.latestTransactions,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 13),
                          fontWeight: FontWeight.bold,
                          color: AppColors.mutedForeground.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                    _PageSizeSelector(
                      value: _pageSize,
                      onChanged: _setPageSize,
                    ),
                  ],
                ),
              ),
            ),
            expensesAsync.when(
              data: (expenses) {
                if (expenses.isEmpty) {
                  return const SliverToBoxAdapter(child: _EmptyState());
                }

                final totalPages = (expenses.length / _pageSize).ceil();
                final safePage = _currentPage.clamp(0, totalPages - 1);
                if (safePage != _currentPage) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) setState(() => _currentPage = safePage);
                  });
                }

                final start = safePage * _pageSize;
                final end = (start + _pageSize).clamp(0, expenses.length);
                final pageItems = expenses.sublist(start, end);

                return SliverPadding(
                  padding: EdgeInsets.fromLTRB(hPad, 0, hPad, bottomPad),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      ...List.generate(pageItems.length, (index) {
                        final expense = pageItems[index];
                        final cat = categoriesAsync.maybeWhen(
                          data: (cats) => cats.firstWhere(
                            (c) => c.id == expense.categoryId,
                            orElse: () => cats.last,
                          ),
                          orElse: () => null,
                        );
                        if (cat == null) return const SizedBox.shrink();
                        return Padding(
                          padding: EdgeInsets.only(
                            bottom: index < pageItems.length - 1 ? 8 : 0,
                          ),
                          child: ExpenseTile(
                            expense: expense,
                            category: cat,
                            onEdit: () =>
                                context.push('/add-expense?id=${expense.id}'),
                            onDelete: () =>
                                _confirmDeleteExpense(context, ref, expense.id),
                          ),
                        );
                      }),
                      if (totalPages > 1) ...[
                        const SizedBox(height: 16),
                        _PaginationBar(
                          currentPage: safePage,
                          totalPages: totalPages,
                          totalItems: expenses.length,
                          pageSize: _pageSize,
                          onPageChanged: (page) =>
                              setState(() => _currentPage = page),
                        ),
                      ],
                    ]),
                  ),
                );
              },
              loading: () => const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => SliverFillRemaining(
                child: Center(child: Text(e.toString())),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PageSizeSelector extends StatelessWidget {
  const _PageSizeSelector({
    required this.value,
    required this.onChanged,
  });

  final int value;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: value,
          isDense: true,
          style: TextStyle(
            fontSize: Responsive.fontSize(context, 12),
            color: AppColors.foreground,
            fontWeight: FontWeight.w600,
          ),
          items: _pageSizeOptions
              .map(
                (size) => DropdownMenuItem(
                  value: size,
                  child: Text('${JalaliUtils.toPersianDigits(size)} ${AppStrings.itemsPerPage}'),
                ),
              )
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
        ),
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.pageSize,
    required this.onPageChanged,
  });

  final int currentPage;
  final int totalPages;
  final int totalItems;
  final int pageSize;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final start = currentPage * pageSize + 1;
    final end = ((currentPage + 1) * pageSize).clamp(0, totalItems);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Text(
            '${AppStrings.showing} ${JalaliUtils.toPersianDigits(start)}–${JalaliUtils.toPersianDigits(end)} ${AppStrings.ofTotal} ${JalaliUtils.toPersianDigits(totalItems)}',
            style: TextStyle(
              fontSize: Responsive.fontSize(context, 11),
              color: AppColors.mutedForeground,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: currentPage > 0
                    ? () => onPageChanged(currentPage - 1)
                    : null,
                icon: const Icon(Icons.chevron_left_rounded),
                tooltip: AppStrings.previousPage,
              ),
              ..._visiblePages(currentPage, totalPages).map((page) {
                final active = page == currentPage;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: Material(
                    color: active ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    child: InkWell(
                      onTap: () => onPageChanged(page),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 32,
                        height: 32,
                        alignment: Alignment.center,
                        child: Text(
                          JalaliUtils.toPersianDigits(page + 1),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: active ? Colors.white : AppColors.foreground,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              IconButton(
                onPressed: currentPage < totalPages - 1
                    ? () => onPageChanged(currentPage + 1)
                    : null,
                icon: const Icon(Icons.chevron_right_rounded),
                tooltip: AppStrings.nextPage,
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<int> _visiblePages(int current, int total) {
    if (total <= 5) return List.generate(total, (i) => i);
    final pages = <int>{current};
    if (current > 0) pages.add(current - 1);
    if (current < total - 1) pages.add(current + 1);
    pages.add(0);
    pages.add(total - 1);
    final sorted = pages.toList()..sort();
    return sorted.length > 5 ? sorted.sublist(0, 5) : sorted;
  }
}

class _MonthSummaryCard extends StatelessWidget {
  const _MonthSummaryCard({required this.expensesAsync});

  final AsyncValue<dynamic> expensesAsync;

  @override
  Widget build(BuildContext context) {
    return expensesAsync.when(
      data: (expenses) {
        var total = 0.0;
        var count = 0;
        final now = DateTime.now();
        for (final e in expenses) {
          if (JalaliUtils.isSameJalaliMonth(e.date, now)) {
            total += e.amount;
            count++;
          }
        }

        return Container(
          padding: EdgeInsets.all(Responsive.scale(context, 20)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, Color(0xFF0A5C5F)],
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A0D7377),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مجموع هزینه‌های ${JalaliUtils.currentJalaliMonthLabel()}',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: Responsive.fontSize(context, 13),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Text(
                        JalaliUtils.formatToman(total),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: Responsive.fontSize(context, 36),
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    AppStrings.toman,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: Responsive.fontSize(context, 13),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${JalaliUtils.toPersianDigits(count)} ${AppStrings.monthTransactions}',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: Responsive.fontSize(context, 12),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const SizedBox(
        height: 140,
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      ),
      error: (_, __) => const SizedBox.shrink(),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final hPad = Responsive.horizontalPadding(context);
    return Container(
      margin: EdgeInsets.all(hPad),
      padding: EdgeInsets.all(Responsive.scale(context, 40)),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border, style: BorderStyle.solid),
      ),
      child: Column(
        children: [
          Container(
            width: Responsive.scale(context, 80),
            height: Responsive.scale(context, 80),
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Text('💸', style: TextStyle(fontSize: Responsive.scale(context, 36))),
          ),
          const SizedBox(height: 16),
          Text(
            AppStrings.emptyTitle,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: Responsive.fontSize(context, 16),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            AppStrings.emptySubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.mutedForeground,
              fontSize: Responsive.fontSize(context, 13),
            ),
          ),
        ],
      ),
    );
  }
}
