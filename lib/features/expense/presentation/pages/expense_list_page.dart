import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/app/providers.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/constants/category_type.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/core/utils/responsive_utils.dart';
import 'package:kharjam/features/expense/presentation/widgets/expense_list_pagination.dart';
import 'package:kharjam/features/expense/presentation/widgets/expense_widgets.dart';
import 'package:kharjam/features/transaction/domain/entities/transaction_list_item.dart';

class ExpenseListPage extends ConsumerStatefulWidget {
  const ExpenseListPage({super.key});

  @override
  ConsumerState<ExpenseListPage> createState() => _ExpenseListPageState();
}

class _ExpenseListPageState extends ConsumerState<ExpenseListPage> {
  int _pageSize = 10;
  int _currentPage = 0;

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TransactionListItem item,
  ) async {
    final ui = context.ui;
    final isIncome = item.kind == TransactionKind.income;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isIncome ? AppStrings.deleteIncomeTitle : AppStrings.deleteExpenseTitle,
        ),
        content: Text(
          isIncome ? AppStrings.deleteIncomeMessage : AppStrings.deleteExpenseMessage,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(AppStrings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: ui.danger),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    final result = isIncome
        ? await ref.read(deleteIncomeUseCaseProvider)(item.id)
        : await ref.read(deleteExpenseUseCaseProvider)(item.id);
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
    final ui = context.ui;
    final expensesAsync = ref.watch(expensesStreamProvider);
    final incomesAsync = ref.watch(incomesStreamProvider);
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final hPad = Responsive.horizontalPadding(context);
    final bottomPad = Responsive.shellScrollBottom(context);

    final transactions = expensesAsync.maybeWhen(
      data: (expenses) => incomesAsync.maybeWhen(
        data: (incomes) => mergeTransactions(expenses: expenses, incomes: incomes),
        orElse: () => <TransactionListItem>[],
      ),
      orElse: () => <TransactionListItem>[],
    );

    final isLoading = expensesAsync.isLoading || incomesAsync.isLoading;
    final hasError = expensesAsync.hasError || incomesAsync.hasError;

    return Scaffold(
      backgroundColor: ui.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Container(
                padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 16),
                decoration: BoxDecoration(
                  color: ui.surface,
                  border: Border(bottom: BorderSide(color: ui.border)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppStrings.appName,
                      style: TextStyle(
                        fontSize: Responsive.fontSize(context, 20),
                        fontWeight: FontWeight.w800,
                        color: ui.primary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => context.push('/settings'),
                      icon: const Icon(Icons.settings_outlined),
                      color: ui.mutedForeground,
                      tooltip: AppStrings.settings,
                    ),
                  ],
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.all(hPad),
                child: _MonthSummaryCard(
                  expensesAsync: expensesAsync,
                  incomesAsync: incomesAsync,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppStrings.allTransactions,
                        style: TextStyle(
                          fontSize: Responsive.fontSize(context, 13),
                          fontWeight: FontWeight.bold,
                          color: ui.mutedForeground.withValues(alpha: 0.9),
                        ),
                      ),
                    ),
                    ExpensePageSizeSelector(
                      value: _pageSize,
                      onChanged: _setPageSize,
                    ),
                  ],
                ),
              ),
            ),
            if (isLoading)
              const SliverFillRemaining(
                child: Center(child: CircularProgressIndicator()),
              )
            else if (hasError)
              SliverFillRemaining(
                child: Center(child: Text(expensesAsync.error.toString())),
              )
            else if (transactions.isEmpty)
              const SliverToBoxAdapter(child: _EmptyState())
            else
              Builder(
                builder: (context) {
                  final pagination = paginateItems(
                    items: transactions,
                    pageSize: _pageSize,
                    currentPage: _currentPage,
                  );
                  if (pagination.safePage != _currentPage) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        setState(() => _currentPage = pagination.safePage);
                      }
                    });
                  }
                  final pageItems = pagination.pageItems;
                  final totalPages = pagination.totalPages;
                  final safePage = pagination.safePage;

                  return SliverPadding(
                    padding: EdgeInsets.fromLTRB(hPad, 0, hPad, bottomPad),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        ...List.generate(pageItems.length, (index) {
                          final item = pageItems[index];
                          final cat = categoriesAsync.maybeWhen(
                            data: (cats) {
                              for (final c in cats) {
                                if (c.id == item.categoryId) return c;
                              }
                              return null;
                            },
                            orElse: () => null,
                          );
                          if (cat == null) return const SizedBox.shrink();
                          final kindParam = item.kind == TransactionKind.income
                              ? 'income'
                              : 'expense';
                          return Padding(
                            padding: EdgeInsets.only(
                              bottom: index < pageItems.length - 1 ? 8 : 0,
                            ),
                            child: TransactionTile(
                              item: item,
                              category: cat,
                              onEdit: () => context.push(
                                '/add-expense?id=${item.id}&kind=$kindParam',
                              ),
                              onDelete: () =>
                                  _confirmDelete(context, ref, item),
                            ),
                          );
                        }),
                        if (totalPages > 1) ...[
                          const SizedBox(height: 16),
                          ExpensePaginationBar(
                            currentPage: safePage,
                            totalPages: totalPages,
                            totalItems: transactions.length,
                            pageSize: _pageSize,
                            onPageChanged: (page) =>
                                setState(() => _currentPage = page),
                          ),
                        ],
                      ]),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _MonthSummaryCard extends StatelessWidget {
  const _MonthSummaryCard({
    required this.expensesAsync,
    required this.incomesAsync,
  });

  final AsyncValue<dynamic> expensesAsync;
  final AsyncValue<dynamic> incomesAsync;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return expensesAsync.when(
      data: (expenses) => incomesAsync.when(
        data: (incomes) {
          var expenseTotal = 0.0;
          var incomeTotal = 0.0;
          var count = 0;
          final now = DateTime.now();
          for (final e in expenses) {
            if (JalaliUtils.isSameJalaliMonth(e.date, now)) {
              expenseTotal += e.amount;
              count++;
            }
          }
          for (final i in incomes) {
            if (JalaliUtils.isSameJalaliMonth(i.date, now)) {
              incomeTotal += i.amount;
              count++;
            }
          }
          final balance = incomeTotal - expenseTotal;

          final primaryHsl = HSLColor.fromColor(ui.primary);
          final gradientEnd = primaryHsl
              .withLightness((primaryHsl.lightness * 0.75).clamp(0.0, 1.0))
              .toColor();

          return Container(
            padding: EdgeInsets.all(Responsive.scale(context, 20)),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [ui.primary, gradientEnd],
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
                  JalaliUtils.currentJalaliMonthLabel(),
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: Responsive.fontSize(context, 13),
                  ),
                ),
                const SizedBox(height: 16),
                _SummaryRow(
                  label: AppStrings.monthIncome,
                  value: JalaliUtils.formatToman(incomeTotal),
                  color: const Color(0xFFBBF7D0),
                ),
                const SizedBox(height: 10),
                _SummaryRow(
                  label: AppStrings.monthExpense,
                  value: JalaliUtils.formatToman(expenseTotal),
                  color: const Color(0xFFFECACA),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(color: Colors.white24, height: 1),
                ),
                _SummaryRow(
                  label: AppStrings.monthBalance,
                  value: JalaliUtils.formatToman(balance),
                  color: Colors.white,
                  large: true,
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
          height: 180,
          child: Center(child: CircularProgressIndicator(color: Colors.white)),
        ),
        error: (_, _) => const SizedBox.shrink(),
      ),
      loading: () => const SizedBox(
        height: 180,
        child: Center(child: CircularProgressIndicator(color: Colors.white)),
      ),
      error: (_, _) => const SizedBox.shrink(),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    required this.color,
    this.large = false,
  });

  final String label;
  final String value;
  final Color color;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white70,
            fontSize: Responsive.fontSize(context, large ? 14 : 12),
          ),
        ),
        Row(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: Responsive.fontSize(context, large ? 24 : 16),
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              AppStrings.toman,
              style: TextStyle(
                color: Colors.white70,
                fontSize: Responsive.fontSize(context, 11),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    final hPad = Responsive.horizontalPadding(context);
    return Container(
      margin: EdgeInsets.all(hPad),
      padding: EdgeInsets.all(Responsive.scale(context, 40)),
      decoration: BoxDecoration(
        color: ui.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: ui.border, style: BorderStyle.solid),
      ),
      child: Column(
        children: [
          Container(
            width: Responsive.scale(context, 80),
            height: Responsive.scale(context, 80),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: ui.primarySoft,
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
            AppStrings.emptyIncomeSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ui.mutedForeground,
              fontSize: Responsive.fontSize(context, 13),
            ),
          ),
        ],
      ),
    );
  }
}
