import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kharjam/app/providers.dart';
import 'package:kharjam/core/constants/nav_icons.dart';
import 'package:kharjam/core/constants/app_strings.dart';
import 'package:kharjam/core/theme/app_ui_colors.dart';
import 'package:kharjam/core/utils/date_utils.dart';
import 'package:kharjam/core/utils/responsive_utils.dart';
import 'package:kharjam/features/category/domain/entities/category_entity.dart';
import 'package:kharjam/features/expense/domain/usecases/expense_usecases.dart';
import 'package:kharjam/features/expense/presentation/widgets/expense_widgets.dart';
import 'package:kharjam/features/report/presentation/models/category_report_args.dart';

class CategoryReportDetailPage extends ConsumerWidget {
  const CategoryReportDetailPage({
    super.key,
    required this.categoryId,
    required this.args,
  });

  final int categoryId;
  final CategoryReportArgs args;

  Future<void> _confirmDeleteExpense(
    BuildContext context,
    WidgetRef ref,
    int id,
  ) async {
    final ui = context.ui;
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
            style: FilledButton.styleFrom(backgroundColor: ui.danger),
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ui = context.ui;
    final categoriesAsync = ref.watch(categoriesStreamProvider);
    final expensesAsync = ref.watch(
      categoryExpensesStreamProvider(
        CategoryDateRangeParams(
          categoryId: categoryId,
          start: args.start,
          end: args.end,
        ),
      ),
    );
    final hPad = Responsive.horizontalPadding(context);

    return Scaffold(
      backgroundColor: ui.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(NavIcons.back),
          onPressed: () => context.pop(),
        ),
        title: categoriesAsync.maybeWhen(
          data: (cats) {
            CategoryEntity? cat;
            for (final c in cats) {
              if (c.id == categoryId) {
                cat = c;
                break;
              }
            }
            if (cat == null) return const Text(AppStrings.report);
            return Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: cat.color.withValues(alpha: 0.15),
                    shape: BoxShape.circle,
                  ),
                  child: Text(cat.icon, style: const TextStyle(fontSize: 16)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    cat.name,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            );
          },
          orElse: () => const Text(AppStrings.report),
        ),
      ),
      body: categoriesAsync.when(
        data: (categories) {
          CategoryEntity? category;
          for (final c in categories) {
            if (c.id == categoryId) {
              category = c;
              break;
            }
          }
          if (category == null) {
            return const Center(child: Text(AppStrings.noData));
          }
          final selectedCategory = category;

          return expensesAsync.when(
            data: (expenses) {
              final total = expenses.fold<double>(0, (s, e) => s + e.amount);
              return CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 12),
                      child: _SummaryCard(
                        category: selectedCategory,
                        args: args,
                        total: total,
                        count: expenses.length,
                      ),
                    ),
                  ),
                  if (expenses.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          AppStrings.noData,
                          style: TextStyle(color: ui.mutedForeground),
                        ),
                      ),
                    )
                  else
                    SliverPadding(
                      padding: EdgeInsets.fromLTRB(hPad, 0, hPad, 24),
                      sliver: SliverList.separated(
                        itemCount: expenses.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final expense = expenses[index];
                          return ExpenseTile(
                            expense: expense,
                            category: selectedCategory,
                            onEdit: () => context.push(
                              '/add-expense?id=${expense.id}',
                            ),
                            onDelete: () => _confirmDeleteExpense(
                              context,
                              ref,
                              expense.id,
                            ),
                          );
                        },
                      ),
                    ),
                ],
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(e.toString())),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.category,
    required this.args,
    required this.total,
    required this.count,
  });

  final CategoryEntity category;
  final CategoryReportArgs args;
  final double total;
  final int count;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: ui.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            args.rangeLabel,
            style: TextStyle(
              fontSize: 13,
              color: ui.mutedForeground,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _StatBlock(
                  label: AppStrings.total,
                  value: JalaliUtils.formatToman(total),
                  suffix: AppStrings.toman,
                ),
              ),
              Container(width: 1, height: 40, color: ui.border),
              Expanded(
                child: _StatBlock(
                  label: AppStrings.shareOfTotal,
                  value:
                      '${JalaliUtils.toPersianDigits(args.percent.toStringAsFixed(0))}٪',
                ),
              ),
              Container(width: 1, height: 40, color: ui.border),
              Expanded(
                child: _StatBlock(
                  label: AppStrings.transactionCount,
                  value: JalaliUtils.toPersianDigits(count.toString()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatBlock extends StatelessWidget {
  const _StatBlock({
    required this.label,
    required this.value,
    this.suffix,
  });

  final String label;
  final String value;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final ui = context.ui;
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: ui.mutedForeground,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (suffix != null) ...[
                const SizedBox(width: 4),
                Text(
                  suffix!,
                  style: TextStyle(
                    fontSize: 11,
                    color: ui.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
